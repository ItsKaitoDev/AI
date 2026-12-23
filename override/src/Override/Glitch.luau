--!strict
-- A pool of thin horizontal bars that jump around inside a box, like a torn picture.
-- The bars keep their size and only move, which is cheap.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Glitch = {}
Glitch.__index = Glitch

local random = Random.new(5)
local JUMPS_PER_SECOND = 20

function Glitch.new(parent: Instance, count: number, longest: number, thickness: number?)
	local parts: { BasePart } = {}
	local parked: { CFrame } = {}
	local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0)) -- under the floor
	local black = Color3.new(0, 0, 0)
	local thickest = thickness or 0.17
	for index = 1, count do
		local length = random:NextNumber(0.15, 1) ^ 1.6 * longest
		local color = Config.Look.Green:Lerp(black, random:NextNumber(0, 0.75))
		if index % 6 == 0 then
			color = Config.Look.Hot
		elseif index % 5 == 0 then
			color = black
		end
		parts[index] = Make.part("Slice", Vector3.new(length, random:NextNumber(0.25, 1) * thickest, 0.06), color, Enum.Material.Neon)
		parts[index].CFrame = away
		parts[index].Parent = parent
		parked[index] = away
	end
	return setmetatable({ parts = parts, parked = parked, frames = table.clone(parked), tick = -1, active = false }, Glitch)
end

-- box is the middle of the area. strength 0-1 sets how many bars show.
function Glitch.draw(self: any, box: CFrame, size: Vector3, strength: number, t: number)
	if strength <= 0 then
		self:hide()
		return
	end
	local tick = math.floor(t * JUMPS_PER_SECOND)
	if tick == self.tick then
		return
	end
	self.tick = tick
	self.active = true
	local count = #self.parts
	for index = 1, count do
		if index / count <= strength then
			self.frames[index] = box
				* CFrame.new(
					-- Crowded in the middle, thinning out to the sides, in front of or behind the body
					(random:NextNumber(-0.5, 0.5) + random:NextNumber(-0.5, 0.5)) / 2 * size.X,
					random:NextNumber(-0.5, 0.5) * size.Y,
					(if random:NextNumber() < 0.7 then -1 else 1) * random:NextNumber(0.3, 0.5) * size.Z
				)
		else
			self.frames[index] = self.parked[index]
		end
	end
	Workspace:BulkMoveTo(self.parts, self.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Glitch.hide(self: any)
	self.tick = -1
	if self.active then
		self.active = false
		Workspace:BulkMoveTo(self.parts, self.parked, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Glitch
