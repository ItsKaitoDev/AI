--!strict
-- Small helpers for drawing glowing lines and text on SurfaceGuis and BillboardGuis.
-- Positions are in the canvas units passed in, and stored as fractions of the canvas,
-- so the same drawing works at any size.

local Draw = {}

export type Canvas = { parent: GuiBase2d, width: number, height: number }

function Draw.box(canvas: Canvas, x: number, y: number, w: number, h: number, color: Color3, transparency: number?): Frame
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromScale(x / canvas.width, y / canvas.height)
	frame.Size = UDim2.fromScale(w / canvas.width, h / canvas.height)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency or 0
	frame.BorderSizePixel = 0
	frame.Parent = canvas.parent
	return frame
end

function Draw.line(canvas: Canvas, x1: number, y1: number, x2: number, y2: number, thickness: number, color: Color3): Frame
	local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local frame = Draw.box(canvas, (x1 + x2) / 2, (y1 + y2) / 2, length + thickness * 0.5, thickness, color)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Rotation = math.deg(math.atan2(y2 - y1, x2 - x1))
	return frame
end

-- Joins the points {x, y, x, y, ...} with lines.
function Draw.outline(canvas: Canvas, points: { number }, thickness: number, color: Color3)
	for i = 1, #points - 3, 2 do
		Draw.line(canvas, points[i], points[i + 1], points[i + 2], points[i + 3], thickness, color)
	end
end

function Draw.text(canvas: Canvas, x: number, y: number, text: string, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(x / canvas.width, y / canvas.height)
	label.Size = UDim2.fromScale(1 - x / canvas.width, size * 1.2 / canvas.height)
	label.Font = Enum.Font.Code
	label.TextSize = size
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = text
	label.Parent = canvas.parent
	return label
end

return Draw
