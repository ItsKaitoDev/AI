--!strict
-- A bright point with a wide horizontal streak, like light hitting a film lens.
-- With star = true it is a four-pointed star instead.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Flare = {}
Flare.__index = Flare

local OVAL_WIDTH = { 0.2, 0.13, 0.07 } -- share of the flare's width at most
local OVAL_LENGTH = { 4, 2.6, 1.4 } -- and at most this many times its height

local function streak(parent: Instance, height: number, width: number, color: Color3, angle: number?): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(width, height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Rotation = angle or 0
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.75),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.65, 0.75),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = frame
	frame.Parent = parent
	return frame
end

-- One long thin ray through the point, tilted by `angle` degrees
function Flare.ray(parent: Instance, angle: number)
	local part = Make.part("Flare", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = part
	streak(gui, 0.016, 1, Config.Look.Green, angle)
	streak(gui, 0.007, 0.8, Config.Look.Hot, angle)
	part.Parent = parent
	return setmetatable({ part = part, gui = gui }, Flare)
end

function Flare.new(parent: Instance, star: boolean?)
	local ovals: { Frame } = {}
	local part = Make.part("Flare", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = part
	if star then
		for _, angle in { 45, -45 } do
			streak(gui, 0.13, 0.95, Config.Look.Green, angle)
			streak(gui, 0.07, 0.75, Config.Look.Hot, angle)
			streak(gui, 0.16, 0.3, Config.Look.Hot, angle)
		end
		streak(gui, 0.02, 1, Config.Look.Hot)
	else
		streak(gui, 0.26, 1, Config.Look.Green)
		streak(gui, 0.08, 0.8, Config.Look.Hot)
		-- A soft bright point: ovals inside each other
		for index, oval in { { 0.2, 1, 0.85 }, { 0.13, 0.72, 0.6 }, { 0.07, 0.45, 0.05 } } do
			local middle = Instance.new("Frame")
			middle.AnchorPoint = Vector2.new(0.5, 0.5)
			middle.Position = UDim2.fromScale(0.5, 0.5)
			middle.Size = UDim2.fromScale(oval[1], oval[2])
			middle.BackgroundColor3 = Config.Look.Hot
			middle.BackgroundTransparency = oval[3]
			middle.BorderSizePixel = 0
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = middle
			middle.Parent = gui
			ovals[index] = middle
		end
	end
	part.Parent = parent
	return setmetatable({ part = part, gui = gui, ovals = ovals }, Flare)
end

-- width and height are in studs. A width of 0 hides it.
function Flare.set(self: any, position: Vector3, width: number, height: number)
	local shown = width > 0.05
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if shown then
		self.part.CFrame = CFrame.new(position)
		self.gui.Size = UDim2.fromScale(width, height)
		-- On a very wide flare the bright point stays small instead of stretching along it.
		for index, oval in self.ovals or {} do
			local across = math.min(OVAL_WIDTH[index], OVAL_LENGTH[index] * height / width)
			oval.Size = UDim2.fromScale(across, oval.Size.Y.Scale)
		end
	end
end

function Flare.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Flare
