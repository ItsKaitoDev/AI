--!strict
-- Full-screen layer: black, single flashes, and the testing readout.

local Players = game:GetService("Players")

local Config = require(script.Parent.Config)
local Ease = require(script.Parent.Ease)

local Overlay = {}

local gui: ScreenGui? = nil
local black: Frame
local topBar: Frame
local bottomBar: Frame
local flash: Frame
local readout: TextLabel
local blocks: { Frame } = {}
local blockTick = -1
local random = Random.new(23)

local function fill(name: string, color: Color3, zIndex: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	return frame
end

function Overlay.open(): ScreenGui
	if not gui then
		local created = Instance.new("ScreenGui")
		created.Name = "OverrideOverlay"
		created.ResetOnSpawn = false
		created.DisplayOrder = 1000
		created.ScreenInsets = Enum.ScreenInsets.None -- cover notches and the top bar area

		flash = fill("Flash", Color3.new(1, 1, 1), 1)
		flash.Parent = created
		for index = 1, 24 do
			local color = if index % 4 == 0 then Color3.new(0, 0, 0) else Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.2, 0.75))
			local block = fill("Block", color, 1)
			block.Visible = false
			block.Parent = created
			blocks[index] = block
		end
		black = fill("Black", Color3.new(0, 0, 0), 2)
		black.Parent = created
		topBar = fill("TopBar", Color3.new(0, 0, 0), 2)
		topBar.Parent = created
		bottomBar = fill("BottomBar", Color3.new(0, 0, 0), 2)
		bottomBar.AnchorPoint = Vector2.new(0, 1)
		bottomBar.Position = UDim2.fromScale(0, 1)
		bottomBar.Parent = created

		readout = Instance.new("TextLabel")
		readout.Name = "Readout"
		readout.Position = UDim2.fromOffset(16, 64)
		readout.Size = UDim2.fromOffset(330, 28)
		readout.BackgroundColor3 = Color3.new(0, 0, 0)
		readout.BackgroundTransparency = 0.3
		readout.TextColor3 = Color3.fromRGB(0, 255, 110)
		readout.Font = Enum.Font.Code
		readout.TextSize = 18
		readout.ZIndex = 3
		readout.Parent = created
		gui = created
	end
	local screen = gui :: ScreenGui
	readout.Visible = Config.Debug.ShowReadout
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screen
end

-- Small blocks that jump a few times a second. They cover little of the screen
-- at once, so this never becomes a full-screen flash.
local function updateBlocks(t: number)
	local amount = 0
	for _, item in Config.ScreenGlitches do
		if t >= item.From and t < item.To then
			amount = item.Amount
		end
	end
	local tick = if amount > 0 then math.floor(t * 10) else -1
	if tick == blockTick then
		return
	end
	blockTick = tick
	for index, block in blocks do
		block.Visible = index <= amount * #blocks
		if block.Visible then
			block.Position = UDim2.fromScale(random:NextNumber(-0.05, 0.95), random:NextNumber(0, 0.97))
			block.Size = UDim2.fromScale(random:NextNumber(0.02, 0.2), random:NextNumber(0.006, 0.035))
		end
	end
end

function Overlay.update(t: number, shotName: string)
	-- Hard cut to black, then a quick reveal.
	black.BackgroundTransparency = Ease.span(t, 0.1, 0.3)

	updateBlocks(t)

	-- TV shutoff: black closes in from top and bottom. Pass 5 adds the green line and glitches.
	local closed = Ease.outCubic(Ease.span(t, Config.Beats.Shutoff, Config.Duration - 0.05))
	topBar.Size = UDim2.fromScale(1, closed / 2)
	bottomBar.Size = UDim2.fromScale(1, closed / 2)

	local strength = 0
	for _, item in Config.Flashes do
		local age = t - item.Time
		if age >= 0 and age < item.Fade then
			strength = item.Peak * (1 - age / item.Fade)
			flash.BackgroundColor3 = item.Color
		end
	end
	flash.BackgroundTransparency = 1 - strength

	if readout.Visible then
		readout.Text = string.format("%05.2f  %s", t, shotName)
	end
end

function Overlay.close()
	if gui then
		gui.Parent = nil
	end
end

return Overlay
