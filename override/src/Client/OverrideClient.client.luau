--!strict
-- The pill, the V key, and asking the server for permission.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any
local Director = require(package:WaitForChild("Director")) :: any
local TestTargets = require(package:WaitForChild("TestTargets")) :: any
local activate = package:WaitForChild("Activate") :: RemoteFunction
local finished = package:WaitForChild("Finished") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "OverridePill"
gui.ResetOnSpawn = false

local pill = Instance.new("TextButton")
pill.Name = "Pill"
pill.AnchorPoint = Vector2.new(0.5, 1)
pill.Position = UDim2.new(0.5, 0, 1, -Config.PillBottomOffset)
pill.Size = UDim2.fromOffset(140, 34)
pill.BackgroundColor3 = Color3.fromRGB(6, 12, 9)
pill.BackgroundTransparency = 0.15
pill.Text = Config.PillText
pill.TextColor3 = Color3.fromRGB(0, 255, 110)
pill.Font = Enum.Font.Code
pill.TextSize = 16
pill.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = pill
local stroke = Instance.new("UIStroke")
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(0, 255, 110)
stroke.Parent = pill
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function setReady(ready: boolean)
	pill.TextTransparency = if ready then 0 else 0.6
	stroke.Transparency = if ready then 0.3 else 0.8
end
setReady(true)
Director.prepare()

local waiting = false
local cooldownToken = 0

local function startCooldown(seconds: number)
	cooldownToken += 1
	local token = cooldownToken
	setReady(false)
	task.delay(seconds, function()
		if token == cooldownToken then
			setReady(true)
		end
	end)
end

local function tryActivate()
	if waiting or Director.isPlaying() then
		return
	end
	waiting = true
	local ok, allowed, seconds = pcall(function()
		return activate:InvokeServer()
	end)
	waiting = false
	if not ok then
		return
	end
	if seconds > 0 then
		startCooldown(seconds)
	end
	if not allowed then
		return
	end
	local started = Director.play(TestTargets.get(), function()
		finished:FireServer()
	end)
	if not started then
		finished:FireServer() -- died while asking: let the server unlock us
	end
end

UserInputService.InputBegan:Connect(function(input, handled)
	if not handled and input.KeyCode == Config.ActivateKey then
		tryActivate()
	end
end)
pill.Activated:Connect(tryActivate) -- touch screens have no V key
