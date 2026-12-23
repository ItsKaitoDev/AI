--!strict
-- A flat glowing circle on the floor that can grow: shockwaves and hit pulses.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Ring = {}
Ring.__index = Ring

-- area is the widest the ring will ever get, in studs.
function Ring.new(parent: Instance, area: number, color: Color3)
	local pixels = math.clamp(1000 / area, 8, 50)
	local sheet = Make.part("RingSheet", Vector3.new(area, 0.05, area), Color3.new(0, 0, 0))
	sheet.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixels
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = sheet
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.BackgroundTransparency = 1
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = circle
	local strokeLine = Instance.new("UIStroke")
	strokeLine.Color = color
	strokeLine.Parent = circle
	circle.Parent = gui
	sheet.Parent = parent
	return setmetatable({ sheet = sheet, gui = gui, circle = circle, line = strokeLine, area = area, pixels = pixels }, Ring)
end

-- position is in set space. across and thickness are studs, strength is 0 to 1.
function Ring.set(self: any, position: Vector3, across: number, thickness: number, strength: number)
	local shown = strength > 0.02 and across > 0.1
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if shown then
		self.sheet.CFrame = CFrame.new(Config.SetOrigin + position)
		local share = math.min(across / self.area, 1)
		self.circle.Size = UDim2.fromScale(share, share)
		self.line.Thickness = math.max(thickness * self.pixels, 1)
		self.line.Transparency = 1 - math.min(strength, 1)
	end
end

function Ring.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Ring
