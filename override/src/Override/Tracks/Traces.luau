--!strict
-- TRACES: white-hot lines that run along circuit paths, one to each target,
-- each arriving exactly as that target is taken over. Also the speed lines.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Traces = {}

local TAIL = 7 -- studs of white-hot line behind each head
local HALO = 12
local RUN = 0.8 -- below 1: the lines leave fast and settle as they arrive
local SPEED_DEPTH = 70

type Strip = { part: BasePart, width: number, from: number, to: number }
type Path = {
	points: { Vector3 },
	marks: { number }, -- distance along the path at each point
	length: number,
	core: { Strip },
	tail: { Strip },
	halo: { Strip },
	flare: any,
	light: Part,
	bits: { { part: BasePart, share: number, at: number, drift: Vector3 } }, -- share: 0-1 along the path
}

local folder: Folder? = nil
local paths: { Path } = {}
local speed: { BasePart } = {}
local speedFrames: { CFrame } = {}
local speedSpots: { Vector3 } = {}
local speedShown = false
local random = Random.new(17)
local away: CFrame

-- Straight runs joined by 45-degree diagonals, like a real circuit board.
local function route(index: number): { Vector3 }
	local target = Stage.home(index).Position
	local x = (index - (Stage.count() + 1) / 2) * 0.8
	local dx = target.X - x
	local side = math.sign(dx)
	local first, second = math.abs(dx) * 0.4, math.abs(dx) * 0.6
	local z = -1.5
	local straight = math.abs(target.Z) - 1.5 - math.abs(dx)
	local points = { Vector3.new(x, 0, z) }
	local function go(sideways: number, forward: number)
		x += sideways * side
		z -= forward
		table.insert(points, Vector3.new(x, 0, z))
	end
	if math.abs(dx) < 0.1 then
		-- The middle one has nowhere to turn, so give it a small jog.
		side = 1
		go(0, straight * 0.3)
		go(1.2, 1.2)
		go(0, straight * 0.3)
		go(-1.2, 1.2)
		go(0, straight * 0.4 - 2.4)
	else
		go(0, straight * 0.3)
		go(first, first)
		go(0, straight * 0.4)
		go(second, second)
		go(0, straight * 0.3)
	end
	return points
end

-- Points the path at its target. Every route has the same number of pieces,
-- so the same parts are reused for any number of targets.
local function aim(path: Path, index: number)
	path.points = route(index)
	path.marks = { 0 }
	for i = 2, #path.points do
		path.marks[i] = path.marks[i - 1] + (path.points[i] - path.points[i - 1]).Magnitude
	end
	path.length = path.marks[#path.marks]
	for _, bit in path.bits do
		bit.at = bit.share * path.length
	end
end

local function strips(parent: Instance, count: number, width: number, color: Color3, transparency: number): { Strip }
	local made = {}
	for index = 1, count do
		local part = Make.part("Trace", Vector3.new(width, 0.04, 1), color, Enum.Material.Neon)
		part.Transparency = transparency
		part.CFrame = away
		part.Parent = parent
		made[index] = { part = part, width = width, from = 0, to = 0 }
	end
	return made
end

-- Lights up the stretch of path between two distances.
local function light(path: Path, set: { Strip }, from: number, to: number, y: number)
	for index, strip in set do
		local low = math.max(from, path.marks[index])
		local high = math.min(to, path.marks[index + 1])
		if high - low < 0.02 then
			low, high = 0, 0
		end
		if low ~= strip.from or high ~= strip.to then
			strip.from, strip.to = low, high
			if high == 0 then
				strip.part.CFrame = away
			else
				local a, b = path.points[index], path.points[index + 1]
				local along = (b - a).Unit
				local start = a + along * (low - path.marks[index]) + Vector3.new(0, y, 0)
				local finish = a + along * (high - path.marks[index]) + Vector3.new(0, y, 0)
				strip.part.Size = Vector3.new(strip.width, 0.04, high - low + strip.width * 0.4)
				strip.part.CFrame = Stage.origin() * CFrame.lookAt((start + finish) / 2, finish + along)
			end
		end
	end
end

local function pointAt(path: Path, distance: number): Vector3
	for index = 1, #path.points - 1 do
		if distance <= path.marks[index + 1] or index == #path.points - 1 then
			local a, b = path.points[index], path.points[index + 1]
			return a + (b - a).Unit * (distance - path.marks[index])
		end
	end
	return path.points[1]
end

function Traces.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Traces"
	folder = created
	away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0))
	local look = Config.Look

	for index = 1, Config.Targets.Most do
		local pieces = #route(index) - 1
		local lamp = Make.part("HeadLight", Vector3.new(0.1, 0.1, 0.1), look.Hot)
		lamp.Transparency = 1
		local glow = Instance.new("PointLight")
		glow.Color = look.Green
		glow.Brightness = 3
		glow.Range = 11
		glow.Shadows = false
		glow.Parent = lamp
		lamp.CFrame = away
		lamp.Parent = created

		local bits = {}
		for i = 1, if low then 5 else 14 do
			local size = random:NextNumber(0.06, 0.2)
			local part = Make.part("Bit", Vector3.new(size * random:NextNumber(1, 2.5), size, 0.05), if i % 3 == 0 then look.Hot else look.Green, Enum.Material.Neon)
			part.CFrame = away
			part.Parent = created
			bits[i] = {
				part = part,
				share = random:NextNumber(0.1, 0.95),
				at = 0,
				drift = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(1, 4), random:NextNumber(-2, 2)),
			}
		end
		paths[index] = {
			points = {},
			marks = {},
			length = 0,
			core = strips(created, pieces, 0.2, look.Green, 0),
			tail = strips(created, pieces, 0.32, look.Hot, 0),
			halo = strips(created, pieces, 1.3, look.Green, 0.72),
			flare = Flare.new(created),
			light = lamp,
			bits = bits,
		}
	end

	for index = 1, if low then 16 else 44 do
		local angle = random:NextNumber(0, math.pi * 2)
		local radius = random:NextNumber(4, 11)
		local part = Make.part("SpeedLine", Vector3.new(0.035, 0.035, random:NextNumber(6, 18)), look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.35, 0.8)), Enum.Material.Neon)
		part.CFrame = away
		part.Parent = created
		speed[index] = part
		speedSpots[index] = Vector3.new(math.cos(angle) * radius * 1.6, math.sin(angle) * radius, random:NextNumber(0, SPEED_DEPTH))
	end
end

function Traces.open(ctx: any)
	Traces.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
	for index = 1, Stage.count() do
		aim(paths[index], index)
	end
	-- Start with everything put away, whatever the last scene left behind
	for _, path in paths do
		for _, set in { path.core, path.tail, path.halo } do
			for _, strip in set do
				strip.from, strip.to = 0, 0
				strip.part.CFrame = away
			end
		end
		for _, bit in path.bits do
			bit.part.CFrame = away
		end
		path.light.CFrame = away
	end
end

function Traces.update(ctx: any, t: number)
	local beats = Config.Beats
	local origin = Stage.origin()

	-- After the takeover the lines stay on the floor and slowly fade.
	local fade = Ease.span(t, beats.Charge, beats.SkullForms)
	local coreColor = Config.Look.Green:Lerp(Color3.new(0, 0, 0), fade)

	for index = 1, Stage.count() do
		local path = paths[index]
		local hit = Stage.hitTime(index)
		local progress = Ease.span(t, Config.TraceLaunch, hit)
		local head = path.length * progress ^ RUN
		local shown = progress > 0 and fade < 1
		local running = progress > 0 and progress < 1

		light(path, path.core, 0, if shown then head else 0, 0.1)
		for _, strip in path.core do
			if strip.to > 0 and strip.part.Color ~= coreColor then
				strip.part.Color = coreColor
			end
		end
		-- The hot tail catches up with the head once the line has arrived.
		local after = math.max(t - hit, 0) / 0.25
		local tailStart = if running or after < 1 then head - TAIL * (1 - math.min(after, 1)) else head
		light(path, path.tail, math.max(tailStart, 0), if shown then head else 0, 0.13)
		light(path, path.halo, math.max(head - HALO * (1 - math.min(after, 1)), 0), if shown then head else 0, 0.08)

		local spot = origin * (pointAt(path, head) + Vector3.new(0, 0.25, 0))
		path.light.CFrame = if running then CFrame.new(spot) else away
		-- Flares are widest at launch, which makes the opening burst.
		local burst = 1 - Ease.span(t, Config.TraceLaunch, Config.TraceLaunch + 0.8)
		path.flare:set(spot, if running then 7 + 20 * burst else 0, 0.8 + 2.2 * burst)

		-- Square sparks thrown up as the head passes
		for _, bit in path.bits do
			local passed = Config.TraceLaunch + (hit - Config.TraceLaunch) * (bit.at / path.length) ^ (1 / RUN)
			local age = t - passed
			if age >= 0 and age < 0.5 then
				bit.part.CFrame = origin * CFrame.new(pointAt(path, bit.at) + bit.drift * age + Vector3.new(0, 0.2, 0))
			elseif bit.part.CFrame ~= away then
				bit.part.CFrame = away
			end
		end
	end

	-- Speed lines rush past the camera
	local racing = t >= beats.Traces - 0.05 and t < beats.Takeover
	if racing or speedShown then
		speedShown = racing
		for index, spot in speedSpots do
			if racing then
				local depth = SPEED_DEPTH - (spot.Z + t * 110) % SPEED_DEPTH
				speedFrames[index] = ctx.camera * CFrame.new(spot.X, spot.Y, -depth)
			else
				speedFrames[index] = away
			end
		end
		Workspace:BulkMoveTo(speed, speedFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Traces.close()
	for _, path in paths do
		path.flare:hide()
	end
end

return Traces
