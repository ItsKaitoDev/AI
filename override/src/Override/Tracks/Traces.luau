--!strict
-- TRACES: glowing comets that run along circuit paths, one to each target,
-- each arriving exactly as that target is taken over. Also the speed lines.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Traces = {}

local vfx = Config.VFX.Traces
local RUN = 0.8 -- below 1: the lines leave fast and settle as they arrive
local SPEED_DEPTH = 70

type Strip = { part: BasePart, width: number, from: number, to: number }
-- One stretch of the fading tail: beams stacked on the same two points
type Piece = { a: Attachment, b: Attachment, beams: { Beam }, on: boolean }
type Path = {
	points: { Vector3 },
	marks: { number }, -- distance along the path at each point
	length: number,
	core: { Strip },
	tail: { Piece },
	glow: any,
	lamp: PointLight,
	flare: any,
	light: Part,
	bits: { { part: BasePart, corner: number, share: number, at: number, drift: Vector3, life: number, spin: number } }, -- corner 0: anywhere along the path
}

local folder: Folder? = nil
local paths: { Path } = {}
local speed: { BasePart } = {}
local speedFrames: { CFrame } = {}
local speedSpots: { Vector3 } = {}
local speedShown = 0
local burst: any
local burstFlare: any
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
		bit.at = if bit.corner > 0 then path.marks[bit.corner] else bit.share * path.length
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

local LAYERS = {
	{ width = vfx.CoreWidth, clear = 0 },
	{ width = vfx.GlowWidth, clear = 0.55 },
	-- High quality adds softer, wider layers, so the edge melts away.
	{ width = vfx.GlowWidth + (vfx.HazeWidth - vfx.GlowWidth) * 0.4, clear = 0.82 },
	{ width = vfx.HazeWidth, clear = 0.93 },
}

local function tailPieces(parent: Instance, count: number, low: boolean): { Piece }
	local holder = Make.part("Tail", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	holder.Transparency = 1
	holder.CFrame = Stage.origin()
	holder.Parent = parent
	local made = {}
	for index = 1, count do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = holder, holder
		local beams = {}
		for layer = 1, if low then 2 else #LAYERS do
			local color = if layer == 1 then Config.Look.Hot else Config.Look.Green
			beams[layer] = Make.beam(holder, a, b, 0, 0, color, 1)
		end
		made[index] = { a = a, b = b, beams = beams, on = false }
	end
	return made
end

-- Draws the tail behind `head`: widest and brightest at the head, gone at the end.
-- power fades the whole tail.
local function drawTail(path: Path, head: number, length: number, power: number)
	local start = math.max(head - length, 0)
	for index, piece in path.tail do
		-- With fewer than five targets, unused lines have no marks yet.
		local first, last = path.marks[index], path.marks[index + 1]
		local from = if last then math.max(start, first) else 0
		local to = if last then math.min(head, last) else 0
		local on = power > 0.02 and to - from > 0.02
		if on ~= piece.on then
			piece.on = on
			for _, beam in piece.beams do
				beam.Enabled = on
			end
		end
		if on then
			local a, b = path.points[index], path.points[index + 1]
			local along = (b - a).Unit
			local lift = Vector3.new(0, 0.2, 0)
			piece.a.Position = a + along * (from - path.marks[index]) + lift
			piece.b.Position = a + along * (to - path.marks[index]) + lift
			local u0 = math.clamp(1 - (head - from) / length, 0, 1) ^ 1.5
			local u1 = math.clamp(1 - (head - to) / length, 0, 1) ^ 1.5
			for layer, beam in piece.beams do
				local style = LAYERS[layer]
				beam.Width0 = style.width * (0.25 + 0.75 * u0)
				beam.Width1 = style.width * (0.25 + 0.75 * u1)
				local solid = (1 - style.clear) * power
				beam.Transparency = NumberSequence.new(1 - solid * u0, 1 - solid * u1)
			end
		end
	end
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
		-- Most sparks fly off the corners, the rest anywhere along the line.
		for i = 1, if low then 8 else 24 do
			local size = random:NextNumber(0.06, 0.2)
			local part = Make.part("Bit", Vector3.new(size * random:NextNumber(1, 2.5), size, 0.05), if i % 3 == 0 then look.Hot else look.Green, Enum.Material.Neon)
			part.CFrame = away
			part.Parent = created
			bits[i] = {
				part = part,
				corner = if i % 4 == 0 then 0 else 2 + i % (pieces - 1),
				share = random:NextNumber(0.1, 0.95),
				at = 0,
				drift = Vector3.new(random:NextNumber(-0.7, 0.7), random:NextNumber(0.25, 1), random:NextNumber(-0.7, 0.4)) * vfx.SparkSpeed,
				life = random:NextNumber(0.5, 1) * vfx.SparkLife,
				spin = random:NextNumber(-14, 14),
			}
		end
		paths[index] = {
			points = {},
			marks = {},
			length = 0,
			core = strips(created, pieces, vfx.RestWidth, look.Green, 0),
			tail = tailPieces(created, pieces, low),
			glow = Glow.point(created, true, not low),
			lamp = glow,
			flare = Flare.new(created),
			light = lamp,
			bits = bits,
		}
	end

	burst = Glow.point(created, true, not low)
	burstFlare = Flare.new(created)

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
		for _, strip in path.core do
			strip.from, strip.to = 0, 0
			strip.part.CFrame = away
		end
		drawTail(path, 0, vfx.Tail, 0)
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

	local heads = Vector3.zero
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
		-- The tail follows the head, then drains into the target and fades.
		local after = math.max(t - hit, 0)
		local arrived = Ease.span(after, 0, 0.35)
		local grown = Ease.outCubic(Ease.span(t, Config.TraceLaunch, Config.TraceLaunch + 0.12))
		drawTail(path, head, vfx.Tail * (1 - 0.7 * arrived), if shown then grown * (1 - arrived) ^ 2 else 0)

		local point = pointAt(path, head)
		local spot = origin * (point + Vector3.new(0, 0.3, 0))
		heads += point
		-- Each head shimmers at its own speed, and flares once as it lands.
		local shimmer = 1 + 0.18 * math.noise(t * (9 + index), index * 3.3)
		local landing = Ease.pulse(t - hit, 0.03, 0.3)
		local power = if running then grown else landing
		path.glow:set(spot, vfx.HeadSize * shimmer * (1 + landing * 0.6), if shown then power else 0)
		path.flare:set(spot, if shown then 8 * power * shimmer else 0, 0.55)
		path.light.CFrame = if power > 0 and shown then CFrame.new(spot) else away
		path.lamp.Brightness = 3 * power

		-- Sparks: thrown up as the head passes, then they fall and shrink away
		for _, bit in path.bits do
			local passed = Config.TraceLaunch + (hit - Config.TraceLaunch) * (bit.at / path.length) ^ (1 / RUN)
			local age = t - passed
			if age >= 0 and age < bit.life then
				local fall = Vector3.new(0, 0.2 - 11 * age * age, 0)
				local position = pointAt(path, bit.at) + bit.drift * age + fall
				bit.part.CFrame = origin * CFrame.new(position.X, math.max(position.Y, 0.1), position.Z) * CFrame.Angles(0, 0, bit.spin * age)
				Make.fade(bit.part, (age / bit.life) ^ 2)
			elseif bit.part.CFrame ~= away then
				bit.part.CFrame = away
			end
		end
	end

	-- One big burst rides with the heads as they launch.
	local launch = Ease.pulse(t - Config.TraceLaunch - 0.08, 0.2, 0.6)
	local center = origin * (heads / Stage.count() + Vector3.new(0, 0.2, 0))
	burst:set(center, vfx.BurstSize * (0.4 + 0.6 * launch), launch)
	burstFlare:set(center, 34 * launch, 1.6 * launch)

	-- Speed lines rush past the camera
	local racing = Ease.outCubic(Ease.span(t, beats.Traces - 0.05, beats.Traces + 0.25)) * (1 - Ease.span(t, beats.Takeover - 0.15, beats.Takeover))
	if racing > 0 or speedShown > 0 then
		speedShown = racing
		for index, spot in speedSpots do
			Make.fade(speed[index], 1 - racing)
			if racing > 0 then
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
	burst:hide()
	burstFlare:hide()
	for _, path in paths do
		path.flare:hide()
		path.glow:hide()
	end
end

return Traces
