--!strict
-- A jagged glowing line made of Beams: used for tendrils and lightning.
-- Positions are in set space.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Bolt = {}
Bolt.__index = Bolt

local JUMPS_PER_SECOND = 22

-- spiky adds a short thin spike at every bend, which gives a crackling edge.
function Bolt.new(parent: Instance, count: number, width: number, color: Color3, transparency: number, spiky: boolean?)
	local holder = Make.part("Bolt", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	holder.Transparency = 1
	holder.CFrame = CFrame.new(Config.SetOrigin)
	local points: { Attachment } = {}
	local beams: { Beam } = {}
	local tips: { Attachment } = {}
	local spikes: { Beam } = {}
	for index = 1, count + 1 do
		local point = Instance.new("Attachment")
		point.Parent = holder
		points[index] = point
		if index > 1 then
			beams[index - 1] = Make.beam(holder, points[index - 1], point, width, width, color, transparency)
		end
		if spiky then
			local tip = Instance.new("Attachment")
			tip.Parent = holder
			tips[index] = tip
			spikes[index] = Make.beam(holder, point, tip, width * 0.6, 0, color, transparency)
		end
	end
	holder.Parent = parent
	return setmetatable({
		points = points,
		beams = beams,
		tips = tips,
		spikes = spikes,
		width = width,
		shown = false,
		thickness = 1,
	}, Bolt)
end

export type Shape = {
	from: Vector3,
	to: Vector3,
	rise: number, -- how high the middle arcs up
	reach: number, -- 0-1, how much of the arc is drawn
	jitter: number, -- studs of sudden crackle
	seed: number,
	thickness: number?, -- multiplies the width
	flow: number?, -- studs of slow waves travelling along the line
	bow: number?, -- studs the middle swings to the side
	spike: number?, -- longest spike, in studs
}

function Bolt.draw(self: any, shape: Shape, t: number)
	local thickness = shape.thickness or 1
	if shape.reach <= 0.01 or thickness <= 0.02 then
		self:hide()
		return
	end
	if not self.shown then
		self.shown = true
		for _, set in { self.beams, self.spikes } do
			for _, beam in set do
				beam.Enabled = true
			end
		end
	end
	if math.abs(thickness - self.thickness) > 0.02 then
		self.thickness = thickness
		for _, beam in self.beams do
			beam.Width0 = self.width * thickness
			beam.Width1 = self.width * thickness
		end
		for _, beam in self.spikes do
			beam.Width0 = self.width * 0.6 * thickness
		end
	end

	local tick = math.floor(t * JUMPS_PER_SECOND)
	local middle = (shape.from + shape.to) / 2 + Vector3.new(shape.bow or 0, shape.rise * 2, 0)
	local last = #self.points - 1
	local flow, spike = shape.flow or 0, shape.spike or 0
	for index, point in self.points do
		local along = (index - 1) / last
		local u = along * shape.reach
		local position = shape.from * ((1 - u) * (1 - u)) + middle * (2 * u * (1 - u)) + shape.to * (u * u)
		-- Loose in the middle, pinned at both ends
		local free = math.sin(along * math.pi) * 2
		local function shake(axis: number): number
			local seed = shape.seed * 5.31 + axis * 7.13
			local crackle = math.noise(seed, index * 0.93 + 0.37, tick * 3.71 + 0.19) * shape.jitter
			local wave = if flow > 0 then math.noise(seed, along * 4 - t * 3.1, 8.5) * flow else 0
			return (crackle + wave) * free
		end
		point.Position = position + Vector3.new(shake(1), shake(2), shake(3))
		local tip = self.tips[index]
		if tip then
			local function poke(axis: number): number
				return math.noise(shape.seed * 3.7 + axis * 11.3, index * 1.71 + 0.4, tick * 2.93 + 0.6) * 2 * spike
			end
			tip.Position = point.Position + Vector3.new(poke(1), poke(2), poke(3))
		end
	end
end

-- Where bend number `index` is now, so another bolt can branch off it
function Bolt.at(self: any, index: number): Vector3
	return self.points[math.min(index, #self.points)].Position
end

function Bolt.hide(self: any)
	if self.shown then
		self.shown = false
		for _, set in { self.beams, self.spikes } do
			for _, beam in set do
				beam.Enabled = false
			end
		end
	end
end

return Bolt
