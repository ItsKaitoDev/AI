--!strict
-- Shared helpers for scenery parts (anchored, no collisions, no shadows) and beams.

local Config = require(script.Parent.Config)

local Make = {}

function Make.part(name: string, size: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- A straight glowing line between two attachments, starting switched off
function Make.beam(parent: Instance, a: Attachment, b: Attachment, startWidth: number, endWidth: number, color: Color3, transparency: number): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0 = a
	beam.Attachment1 = b
	beam.Width0 = startWidth
	beam.Width1 = endWidth
	beam.Color = ColorSequence.new(color)
	beam.Transparency = NumberSequence.new(transparency)
	beam.Segments = 1
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = 3
	beam.Enabled = false
	if Config.Images.SoftStreak ~= "" then
		beam.Texture = Config.Images.SoftStreak
	end
	beam.Parent = parent
	return beam
end

-- Sets transparency only when it has changed enough to see.
function Make.fade(part: BasePart, transparency: number)
	local step = math.floor(math.clamp(transparency, 0, 1) * 20 + 0.5) / 20
	if part.Transparency ~= step then
		part.Transparency = step
	end
end

return Make
