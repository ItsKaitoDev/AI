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
local edges: { Frame } = {} -- green lines at the top, middle and bottom of the shrinking picture
local glows: { Frame } = {} -- soft light around each of those lines
local spot: Frame -- white point on the middle line
local scraps: { Frame } = {} -- green pieces left on the black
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

		for index = 1, 12 do
			local scrap = fill("Scrap", Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.35, 0.8)), 3)
			scrap.Size = UDim2.fromScale(random:NextNumber(0.02, 0.15), random:NextNumber(0.004, 0.028))
			-- Half above the picture, half below
			local y = if index % 2 == 0 then random:NextNumber(0.03, 0.3) else random:NextNumber(0.7, 0.95)
			scrap.Position = UDim2.fromScale(random:NextNumber(0.05, 0.85), y)
			scrap.Parent = created
			scraps[index] = scrap
		end
		for index = 1, 3 do
			local edge = fill("Edge", if index == 2 then Config.Look.Hot else Config.Look.Green, 4)
			edge.AnchorPoint = Vector2.new(0.5, 0.5)
			edge.Parent = created
			edges[index] = edge
			local glow = fill("EdgeGlow", Config.Look.Green, 4)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			local gradient = Instance.new("UIGradient")
			gradient.Rotation = 90 -- fades up and down
			gradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.35, 0.85),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.65, 0.85),
				NumberSequenceKeypoint.new(1, 1),
			})
			gradient.Parent = glow
			glow.Parent = created
			glows[index] = glow
		end
		spot = fill("Spot", Color3.new(1, 1, 1), 5)
		spot.AnchorPoint = Vector2.new(0.5, 0.5)
		spot.Size = UDim2.fromScale(0.012, 0.03)
		spot.Position = UDim2.fromScale(0.5, 0.5)
		spot.Parent = created

		readout = Instance.new("TextLabel")
		readout.Name = "Readout"
		readout.Position = UDim2.fromOffset(16, 64)
		readout.Size = UDim2.fromOffset(330, 28)
		readout.BackgroundColor3 = Color3.new(0, 0, 0)
		readout.BackgroundTransparency = 0.3
		readout.TextColor3 = Color3.fromRGB(0, 255, 110)
		readout.Font = Enum.Font.Code
		readout.TextSize = 18
		readout.ZIndex = 6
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

-- Like an old TV: the picture is squeezed to a band, then a line, then a point.
local function updateShutoff(t: number)
	local start, finish = Config.Beats.Shutoff, Config.Duration
	local band = Ease.outCubic(Ease.span(t, start, start + 0.07)) * 0.72
	-- Holds for a moment, then snaps shut faster and faster.
	local closed = band + (1 - band) * Ease.inQuad(Ease.span(t, start + 0.12, start + 0.19))
	topBar.Size = UDim2.fromScale(1, closed / 2)
	bottomBar.Size = UDim2.fromScale(1, closed / 2)

	local active = t >= start
	local width = 1 - Ease.inQuad(Ease.span(t, start + 0.2, finish - 0.04))
	local half = (1 - closed) / 2
	for index, edge in edges do
		edge.Visible = active and width > 0
		if edge.Visible then
			local side = index - 2
			edge.Position = UDim2.fromScale(0.5, 0.5 + side * half)
			-- The middle line swells as the picture slams into it.
			local slam = Ease.pulse(t - start - 0.17, 0.02, 0.14)
			edge.Size = UDim2.fromScale(width, if side == 0 then 0.005 + 0.008 * slam else 0.003)
			glows[index].Position = edge.Position
			glows[index].Size = UDim2.fromScale(width, Config.VFX.Shutoff.LineGlow * (if side == 0 then 1 + slam else 0.6))
		end
		glows[index].Visible = edge.Visible
	end
	-- What is left is a bright point that shrinks away.
	local left = 1 - Ease.inQuad(Ease.span(t, start + 0.22, finish - 0.02))
	spot.Visible = active and left > 0
	spot.Size = UDim2.fromScale(0.01 * left, 0.028 * left)
	for index, scrap in scraps do
		scrap.Visible = active and t < start + 0.12 + index * 0.007
	end
end

function Overlay.update(t: number, shotName: string)
	-- Hard cut to black, then a quick reveal.
	black.BackgroundTransparency = Ease.span(t, 0.1, 0.3)

	updateBlocks(t)

	updateShutoff(t)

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
