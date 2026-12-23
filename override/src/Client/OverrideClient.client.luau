--!strict
-- The pill, the V key, asking the server for permission, and the message targets see.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any
local Director = require(package:WaitForChild("Director")) :: any
local TargetScreen = require(package:WaitForChild("TargetScreen")) :: any
local TestTargets = require(package:WaitForChild("TestTargets")) :: any
local activate = package:WaitForChild("Activate") :: RemoteFunction
local finished = package:WaitForChild("Finished") :: RemoteEvent
local targeted = package:WaitForChild("Targeted") :: RemoteEvent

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
local messageToken = 0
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

-- Shows a short message on the pill, then its normal text again.
local function say(message: string)
	messageToken += 1
	local token = messageToken
	pill.Text = message
	task.delay(1.2, function()
		if token == messageToken then
			pill.Text = Config.PillText
		end
	end)
end

-- The characters to copy: the server's targets, or stand-ins when testing alone.
local function charactersOf(players: { Player }): { Model }
	if #players == 0 then
		return TestTargets.get()
	end
	local characters = {}
	for _, player in players do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	return characters
end

local function tryActivate()
	if waiting or Director.isPlaying() then
		return
	end
	waiting = true
	local ok, allowed, seconds, detail = pcall(function()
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
		if detail then
			say(detail)
		end
		return
	end
	local started = Director.play(charactersOf(detail), function()
		finished:FireServer()
	end)
	if not started then
		finished:FireServer() -- died while asking: let the server unlock us
	end
end

targeted.OnClientEvent:Connect(function(held: boolean)
	if held then
		TargetScreen.show()
	else
		TargetScreen.hide()
	end
end)

UserInputService.InputBegan:Connect(function(input, handled)
	if not handled and input.KeyCode == Config.ActivateKey then
		tryActivate()
	end
end)
pill.Activated:Connect(tryActivate) -- touch screens have no V key
