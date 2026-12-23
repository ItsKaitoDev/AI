--!strict
-- A jagged glowing line made of Beams: used for tendrils and lightning.
-- Positions are in set space.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Bolt = {}
Bolt.__index = Bolt

local JUMPS_PER_SECOND = 22

function Bolt.new(parent: Instance, count: number, width: number, color: Color3, transparency: number)
	local holder = Make.part("Bolt", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	holder.Transparency = 1
	holder.CFrame = CFrame.new(Config.SetOrigin)
	local points: { Attachment } = {}
	local beams: { Beam } = {}
	for index = 1, count + 1 do
		local point = Instance.new("Attachment")
		point.Parent = holder
		points[index] = point
		if index > 1 then
			local beam = Instance.new("Beam")
			beam.Attachment0 = points[index - 1]
			beam.Attachment1 = point
			beam.Color = ColorSequence.new(color)
			beam.Transparency = NumberSequence.new(transparency)
			beam.Width0 = width
			beam.Width1 = width
			beam.Segments = 1
			beam.FaceCamera = true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Brightness = 3
			beam.Enabled = false
			beam.Parent = holder
			beams[index - 1] = beam
		end
	end
	holder.Parent = parent
	return setmetatable({ points = points, beams = beams, width = width, shown = false, thickness = 1 }, Bolt)
end

export type Shape = {
	from: Vector3,
	to: Vector3,
	rise: number, -- how high the middle arcs up
	reach: number, -- 0-1, how much of the arc is drawn
	jitter: number, -- studs
	seed: number,
	thickness: number?, -- multiplies the width
}

function Bolt.draw(self: any, shape: Shape, t: number)
	if shape.reach <= 0.01 then
		self:hide()
		return
	end
	if not self.shown then
		self.shown = true
		for _, beam in self.beams do
			beam.Enabled = true
		end
	end
	local thickness = shape.thickness or 1
	if thickness ~= self.thickness then
		self.thickness = thickness
		for _, beam in self.beams do
			beam.Width0 = self.width * thickness
			beam.Width1 = self.width * thickness
		end
	end

	local tick = math.floor(t * JUMPS_PER_SECOND)
	local middle = (shape.from + shape.to) / 2 + Vector3.new(0, shape.rise * 2, 0)
	local last = #self.points - 1
	for index, point in self.points do
		local along = (index - 1) / last
		local u = along * shape.reach
		local position = shape.from * ((1 - u) * (1 - u)) + middle * (2 * u * (1 - u)) + shape.to * (u * u)
		-- Loose in the middle, pinned at both ends
		local loose = math.sin(along * math.pi) * shape.jitter * 2
		local function shake(axis: number): number
			return math.noise(shape.seed * 5.31 + axis * 7.13, index * 0.93 + 0.37, tick * 3.71 + 0.19) * loose
		end
		point.Position = position + Vector3.new(shake(1), shake(2), shake(3))
	end
end

function Bolt.hide(self: any)
	if self.shown then
		self.shown = false
		for _, beam in self.beams do
			beam.Enabled = false
		end
	end
end

return Bolt
