--!strict
-- Runs the scene. One clock (os.clock since the start) drives everything, and
-- one cleanup path puts everything back, however the scene ends.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)
local FrameRate = require(script.Parent.FrameRate)
local Overlay = require(script.Parent.Overlay)
local Shots = require(script.Parent.Shots)
local Snapshot = require(script.Parent.Snapshot)
local Stage = require(script.Parent.Stage)

-- Each track has open(ctx), update(ctx, t) and close(). Those with prepare(low)
-- build their parts once, when you join, and reuse them every time.
local tracks: { any } = {
	require(script.Parent.Tracks.World),
	require(script.Parent.Tracks.CodeRain),
	require(script.Parent.Tracks.Motes),
	require(script.Parent.Tracks.Terminals),
	require(script.Parent.Tracks.Traces),
	require(script.Parent.Tracks.Rigs),
	require(script.Parent.Tracks.Collapse),
	require(script.Parent.Tracks.Skull),
	require(script.Parent.Tracks.Explosion),
	require(script.Parent.Tracks.Hero),
	require(script.Parent.Tracks.Sound),
	require(script.Parent.Tracks.Tendrils), -- after Hero, because it follows the hand
}

local STEP_NAME = "OverrideScene"
local HERO_WALK = -7 -- how far the hero walks toward the camera in ARMY

local Director = {}

local stopCurrent: ((reason: string) -> ())? = nil

local function lockControls(): () -> ()
	local scripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if not module then
		return function() end -- custom controls: the server's anchor still holds you
	end
	local ok, controls = pcall(function()
		return (require(module) :: any):GetControls()
	end)
	if not ok or not controls or controls.controlsEnabled == false then
		return function() end
	end
	controls:Disable()
	return function()
		controls:Enable()
	end
end

local function hideCoreGui(): () -> ()
	local hidden = {}
	for _, item in Enum.CoreGuiType:GetEnumItems() do
		if item ~= Enum.CoreGuiType.All then
			pcall(function()
				if StarterGui:GetCoreGuiEnabled(item) then
					StarterGui:SetCoreGuiEnabled(item, false)
					table.insert(hidden, item)
				end
			end)
		end
	end
	return function()
		for _, item in hidden do
			pcall(function()
				StarterGui:SetCoreGuiEnabled(item, true)
			end)
		end
	end
end

local function setLighting(snapshot: any)
	-- Night with no sun: only the ambient color and the set's own lights remain.
	local black = Color3.new(0, 0, 0)
	local values = {
		ClockTime = 0,
		Brightness = 0,
		ExposureCompensation = 0,
		Ambient = Config.Look.Ambient,
		OutdoorAmbient = Config.Look.Ambient,
		ColorShift_Top = black,
		ColorShift_Bottom = black,
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		GlobalShadows = false,
		FogColor = black,
		FogStart = 60,
		FogEnd = 190,
	}
	for property, value in values :: { [string]: any } do
		snapshot:set(Lighting, property, value)
	end
	for _, container in { Lighting, Workspace.CurrentCamera } :: { Instance } do
		for _, effect in container:GetChildren() do
			if effect:IsA("PostEffect") then
				snapshot:set(effect, "Enabled", false)
			elseif effect:IsA("Atmosphere") then
				snapshot:set(effect, "Density", 0)
				snapshot:set(effect, "Haze", 0)
				snapshot:set(effect, "Glare", 0)
			end
		end
	end
	local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		snapshot:set(clouds, "Enabled", false)
	end
end

local function lowQuality(): boolean
	if Config.Quality == "Auto" then
		return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end
	return Config.Quality == "Low"
end

-- Builds the set ahead of time, so pressing V does not cause a hitch.
function Director.prepare()
	for _, track in tracks do
		if track.prepare then
			track.prepare(lowQuality())
		end
	end
end

function Director.isPlaying(): boolean
	return stopCurrent ~= nil
end

function Director.stop(reason: string)
	if stopCurrent then
		stopCurrent(reason)
	end
end

-- targets: 1 to 5 characters, R6 or R15. They are copied, never changed.
-- Unusable entries are skipped.
-- Returns false if you have no living character or no target is usable. onEnded always fires exactly once
-- after a true return, and only when everything has been restored.
function Director.play(targets: { Model }, onEnded: (reason: string) -> ()): boolean
	if stopCurrent then
		return false
	end
	local player = Players.LocalPlayer
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not character
		or not humanoid
		or humanoid.Health <= 0
		or not character:FindFirstChild("HumanoidRootPart")
		or not character:FindFirstChild("Head")
	then
		return false
	end

	local usable = Stage.usable(targets)
	if #usable == 0 then
		return false
	end

	local undo: { () -> () } = {}
	local ended = false

	local function finish(reason: string)
		if ended then
			return
		end
		ended = true
		-- Last thing changed is the first thing restored. One failure never blocks the rest.
		for index = #undo, 1, -1 do
			local ok, message = pcall(undo[index])
			if not ok then
				warn("[Override] cleanup problem:", message)
			end
		end
		stopCurrent = nil
		onEnded(reason)
	end
	stopCurrent = finish

	local function setup()
		local function listen(signal: RBXScriptSignal, callback: (...any) -> ())
			local connection = signal:Connect(callback)
			table.insert(undo, function()
				connection:Disconnect()
			end)
		end
		listen(humanoid.Died, function()
			finish("died")
		end)
		listen(player.CharacterRemoving, function()
			finish("character removed")
		end)

		table.insert(undo, lockControls())

		local snapshot = Snapshot.new()
		table.insert(undo, function()
			snapshot:restore()
		end)

		-- Camera
		local camera = Workspace.CurrentCamera
		local savedView = camera.CFrame
		table.insert(undo, function()
			camera.CFrame = savedView -- so you end up looking the same way as before
		end)
		snapshot:set(camera, "CameraType", Enum.CameraType.Scriptable)
		setLighting(snapshot)

		-- UI, including any that appears mid-scene
		local overlay = Overlay.open()
		table.insert(undo, Overlay.close)
		local playerGui = overlay.Parent :: Instance
		local function hide(item: Instance)
			if item:IsA("LayerCollector") and item ~= overlay then
				snapshot:set(item, "Enabled", false)
			end
		end
		for _, item in playerGui:GetChildren() do
			hide(item)
		end
		listen(playerGui.ChildAdded, hide)
		table.insert(undo, hideCoreGui())
		snapshot:set(UserInputService, "MouseIconEnabled", false)

		-- Set and actors
		local ctx: any = Stage.open(usable)
		table.insert(undo, ctx.close)
		ctx.heroWalk = HERO_WALK
		ctx.low = lowQuality()
		for _, track in tracks do
			table.insert(undo, track.close)
			track.open(ctx)
		end
		local shots = Shots.build(ctx.headY, HERO_WALK, #usable)
		local origin = Stage.origin()

		-- The master clock
		local speed = FrameRate.new()
		local startedAt = os.clock()
		local function step()
			local t = Config.Debug.StartAt + (os.clock() - startedAt) * Config.Debug.TimeScale
			if t >= Config.Duration then
				speed:report(ctx.low)
				finish("completed")
				return
			end
			speed:frame(os.clock(), t)
			local ok, message = xpcall(function()
				snapshot:hold()
				local shot = Shots.find(shots, t)
				local view, fov = Shots.sample(shot, t)
				ctx.camera = origin * view * Shots.shake(t)
				camera.CFrame = ctx.camera
				for _, track in tracks do
					track.update(ctx, t)
				end
				snapshot:set(camera, "FieldOfView", fov)
				Overlay.update(t, shot.name)
			end, debug.traceback)
			if not ok then
				warn("[Override] stopped by an error:", message)
				finish("error")
			end
		end
		step() -- first frame now, so there is no flash of the wrong view
		if not ended then
			RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 1, step)
			table.insert(undo, function()
				RunService:UnbindFromRenderStep(STEP_NAME)
			end)
		end
	end

	local ok, message = xpcall(setup, debug.traceback)
	if not ok then
		warn("[Override] could not start:", message)
		finish("error")
	end
	return true
end

return Director
