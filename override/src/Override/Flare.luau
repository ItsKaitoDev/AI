--!strict
-- A bright point with a wide horizontal streak, like light hitting a film lens.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Flare = {}
Flare.__index = Flare

local function streak(parent: Instance, height: number, width: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(width, height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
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

function Flare.new(parent: Instance)
	local part = Make.part("Flare", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = part
	streak(gui, 0.35, 1, Config.Look.Green)
	streak(gui, 0.12, 0.8, Config.Look.Hot)
	streak(gui, 1, 0.16, Config.Look.Hot)
	part.Parent = parent
	return setmetatable({ part = part, gui = gui }, Flare)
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
	end
end

function Flare.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Flare
