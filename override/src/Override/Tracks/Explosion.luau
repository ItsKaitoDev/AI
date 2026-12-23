--!strict
-- EXPLOSION: everything is sucked inward for a moment, then the blast: a ragged
-- white core, a shockwave dome, ground rings, streaks, lightning, debris and embers.

local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Ring = require(script.Parent.Parent.Ring)
local Stage = require(script.Parent.Parent.Stage)

local Explosion = {}

local beats = Config.Beats
local vfx = Config.VFX.Explosion
local BOOM = beats.Explosion + vfx.PullTime
local LENGTH = beats.Army - BOOM
local GRAVITY = 26
local BOLT_BENDS = 9

type Kind = "ray" | "debris" | "ember"
type Shard = {
	kind: Kind,
	direction: Vector3,
	speed: number,
	start: number,
	born: number, -- seconds after the blast
	life: number,
	drag: number,
	spin: Vector3,
	pulled: boolean, -- also rushes inward before the blast
}
type Spike = { tip: Attachment, beams: { Beam }, direction: Vector3, length: number, peak: number, fade: number }
type Lightning = { core: any, glow: any?, branch: any, to: Vector3, fork: Vector3, from: number }

local folder: Folder? = nil
local core: Part, haze: Part, dome: Part, inner: Part, lamp: Part, light: PointLight
local coreGlow: any, heart: any, floorGlow: any, flare: any, hotRing: any, greenRing: any
local parts: { BasePart } = {}
local shards: { Shard } = {}
local frames: { CFrame } = {}
local spikes: { Spike } = {}
local bolts: { Lightning } = {}
local random = Random.new(97)
local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 60, 0))
local black = Color3.new(0, 0, 0)

local function direction(lowest: number): Vector3
	local angle = random:NextNumber(0, math.pi * 2)
	local up = random:NextNumber(lowest, 1)
	local flat = math.sqrt(1 - up * up)
	return Vector3.new(math.cos(angle) * flat, up, math.sin(angle) * flat)
end

local function ball(name: string, color: Color3, material: Enum.Material): Part
	local p = Make.part(name, Vector3.one, color, material)
	p.Shape = Enum.PartType.Ball
	p.CFrame = Stage.origin() * CFrame.new(Config.Skull.Center)
	return p
end

local function addShard(parent: Instance, name: string, size: Vector3, color: Color3, shard: Shard)
	local part = Make.part(name, size, color, Enum.Material.Neon)
	part.CFrame = away
	part.Parent = parent
	table.insert(parts, part)
	table.insert(shards, shard)
end

function Explosion.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Explosion"
	folder = created
	local look = Config.Look
	local center = Config.Skull.Center

	core = ball("Core", Color3.fromRGB(235, 255, 242), Enum.Material.Neon)
	haze = ball("Haze", look.Green, Enum.Material.Neon)
	dome = ball("Dome", look.Green, Enum.Material.ForceField) -- bright edge, clear middle
	inner = ball("Dome", look.Green, Enum.Material.ForceField)
	core.Parent, haze.Parent, dome.Parent, inner.Parent = created, created, created, created
	coreGlow = Glow.point(created, true, not low)
	heart = Glow.point(created, true, not low)
	floorGlow = Glow.floor(created, false, not low)
	hotRing = Ring.new(created, vfx.RingSize + 6, look.Hot)
	greenRing = Ring.new(created, vfx.RingSize + 6, look.Green)

	-- Tapered spikes make the core a ragged burst. Each has its own length and life.
	local holder = Make.part("Spikes", Vector3.new(0.05, 0.05, 0.05), black)
	holder.Transparency = 1
	holder.CFrame = Stage.origin() * CFrame.new(center)
	holder.Parent = created
	local middle = Instance.new("Attachment")
	middle.Parent = holder
	for index = 1, if low then 22 else 60 do
		local tip = Instance.new("Attachment")
		tip.Parent = holder
		local width = random:NextNumber(2, 6.5)
		local beams = { Make.beam(holder, middle, tip, width, 0, look.Hot, 0) }
		if not low and index % 2 == 0 then
			table.insert(beams, Make.beam(holder, middle, tip, math.min(width * 2.4, 10), 0, look.Green, 0.7))
		end
		spikes[index] = {
			tip = tip,
			beams = beams,
			direction = direction(-0.8),
			length = vfx.SpikeLongest * random:NextNumber(0.35, 1),
			peak = random:NextNumber(0.06, 0.2),
			fade = random:NextNumber(0.35, 0.6),
		}
	end

	for index = 1, if low then 40 else 140 do
		local color = if index % 4 == 0 then look.Hot else look.Green:Lerp(black, random:NextNumber(0, 0.5))
		local thin = random:NextNumber(0.05, 0.22)
		addShard(created, "Ray", Vector3.new(thin, thin, random:NextNumber(5, 30)), color, {
			kind = "ray",
			direction = direction(-0.35),
			speed = random:NextNumber(60, 170),
			start = random:NextNumber(4, 12),
			born = random:NextNumber(0, 1) ^ 2 * 0.35,
			life = random:NextNumber(0.3, 0.6),
			drag = random:NextNumber(2, 3.4),
			spin = Vector3.zero,
			pulled = index % 3 == 0,
		})
	end
	for index = 1, if low then 26 else 80 do
		local size = random:NextNumber(0.55, 1.2) ^ 2
		local color = if index % 6 == 0 then look.Hot else look.Green:Lerp(black, random:NextNumber(0, 0.65))
		addShard(created, "Debris", Vector3.new(size * random:NextNumber(1, 2.2), size, size * 0.3), color, {
			kind = "debris",
			direction = direction(-0.2),
			speed = random:NextNumber(22, 80),
			start = random:NextNumber(3, 9),
			born = 0,
			life = random:NextNumber(0.5, 0.7),
			drag = random:NextNumber(1.6, 3),
			spin = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9)),
			pulled = false,
		})
	end
	for index = 1, if low then 14 else 60 do
		local size = random:NextNumber(0.08, 0.24)
		addShard(created, "Ember", Vector3.new(size, size, size), if index % 3 == 0 then look.Hot else look.Green, {
			kind = "ember",
			direction = direction(-0.3),
			speed = random:NextNumber(30, 95),
			start = random:NextNumber(3, 8),
			born = random:NextNumber(0.04, 0.2),
			life = 1, -- they outlast the shot
			drag = random:NextNumber(4, 7),
			spin = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(-3, 3), 0),
			pulled = false,
		})
	end

	for index = 1, if low then 4 else 7 do
		local to = center + direction(-0.35) * random:NextNumber(23, 35)
		bolts[index] = {
			core = Bolt.new(created, BOLT_BENDS, 0.32, look.Hot, 0),
			glow = if low then nil else Bolt.new(created, BOLT_BENDS, 1.3, look.Green, 0.72),
			branch = Bolt.new(created, 4, 0.18, look.Hot, 0.1),
			to = to,
			fork = direction(-0.5) * random:NextNumber(6, 11),
			from = (index % 4) * 0.09,
		}
	end

	flare = Flare.new(created)
	lamp = Make.part("BlastLight", Vector3.new(0.05, 0.05, 0.05), look.Green)
	lamp.Transparency = 1
	lamp.CFrame = Stage.origin() * CFrame.new(0, 12, -14)
	light = Instance.new("PointLight")
	light.Color = look.KeyLight
	light.Range = 45
	light.Shadows = false
	light.Parent = lamp
	lamp.Parent = created
end

function Explosion.open(ctx: any)
	Explosion.prepare(ctx.low)
end

local function hide()
	for _, item in { flare, coreGlow, heart, floorGlow, hotRing, greenRing } do
		item:hide()
	end
	for _, bolt in bolts do
		bolt.core:hide()
		bolt.branch:hide()
		if bolt.glow then
			bolt.glow:hide()
		end
	end
end

local function updateShards(age: number, pull: number)
	local origin, center = Stage.origin(), Config.Skull.Center
	for index, shard in shards do
		local part = parts[index]
		local life = age - shard.born
		if age < 0 and shard.pulled then
			-- Before the blast: streaks rush in toward the middle
			local position = center + shard.direction * (12 + 26 * (1 - pull ^ 2))
			frames[index] = origin * CFrame.lookAt(position, position + shard.direction)
			Make.fade(part, 1 - 0.7 * pull)
			continue
		elseif age < 0 or life < 0 or life > shard.life then
			frames[index] = away
			continue
		end
		-- Fast at first, then drag takes over
		local distance = shard.start + shard.speed * 1.6 * (1 - math.exp(-life * shard.drag)) / shard.drag
		local position = center + shard.direction * distance
		if shard.kind == "ray" then
			frames[index] = origin * CFrame.lookAt(position, position + shard.direction)
			Make.fade(part, (life / shard.life) ^ 2)
		else
			if shard.kind == "debris" then
				position -= Vector3.new(0, GRAVITY * life * life / 2, 0)
				Make.fade(part, (life / shard.life) ^ 4)
			else
				local sway = math.noise(index * 0.77, life * 2.5) * 3
				position += Vector3.new(sway * life, vfx.Embers * life * 4, 0)
				Make.fade(part, 0.45 + 0.9 * math.noise(index * 1.3, life * 9)) -- each flickers alone
			end
			local spin = shard.spin * life
			frames[index] = origin * CFrame.new(position) * CFrame.Angles(spin.X, spin.Y, spin.Z)
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Explosion.update(ctx: any, t: number)
	local active = t >= beats.Explosion and t < beats.Army
	Stage.show(folder :: Folder, active)
	if not active then
		hide()
		return
	end
	local origin, center = Stage.origin(), Config.Skull.Center
	local age = t - BOOM
	local pull = Ease.span(t, beats.Explosion, BOOM)
	local whole = Ease.span(age, 0, LENGTH)
	local boom = age >= 0
	updateShards(age, pull)

	-- Core: a small point during the pull, a peak just after the blast, then a slow fade
	local peak = Ease.pulse(age, 0.09, LENGTH - 0.05)
	local grown = if boom then Ease.outCubic(math.min(age / 0.16, 1)) else 0
	core.Size = Vector3.one * (if boom then 4 + 6 * grown * (1 - whole * 0.5) else 0.5 + 4 * Ease.inQuad(pull))
	Make.fade(core, if boom then Ease.span(whole, 0.1, 0.6) else 0)
	-- The glows sit slightly toward the camera, so the blast stays behind them.
	local middle = (origin * CFrame.new(center)).Position
	local toward = (ctx.camera.Position - middle).Unit
	heart:set(
		middle + toward * 7,
		if boom then vfx.HeartSize * (0.4 + 0.6 * grown) * (1 + 0.06 * math.noise(t * 14, 2.5)) else 0,
		peak ^ 0.6
	)
	coreGlow:set(
		middle + toward * 6,
		if boom then vfx.CoreSize * (0.45 + 0.55 * grown) else 9 + 12 * pull,
		if boom then math.sqrt(peak) else pull * 0.8
	)
	for _, spike in spikes do
		local power = Ease.pulse(age, spike.peak, spike.fade)
		local on = power > 0.02
		if on then
			spike.tip.Position = spike.direction * spike.length * (0.35 + 0.65 * Ease.outCubic(math.min(age / spike.peak, 1)))
		end
		for index, beam in spike.beams do
			if beam.Enabled ~= on then
				beam.Enabled = on
			end
			if on then
				local solid = (if index == 1 then 1 else 0.35) * power
				beam.Transparency = NumberSequence.new(1 - solid, 1 - solid * 0.25)
			end
		end
	end

	-- Shockwave dome: bursts out, keeps creeping, thins to nothing
	local spread = if boom then Ease.outCubic(math.min(age / 0.38, 1)) else 0
	local wide = vfx.DomeSize * (0.12 + 0.82 * spread + 0.06 * whole)
	local thin = Ease.span(whole, 0.35, 1) ^ 1.6
	dome.Size = Vector3.one * wide
	inner.Size = Vector3.one * wide * 0.965
	haze.Size = Vector3.one * wide * 0.94
	Make.fade(dome, if boom then thin else 1)
	Make.fade(inner, if boom then 0.3 + 0.7 * thin else 1)
	Make.fade(haze, if boom then 0.8 + 0.2 * Ease.outCubic(whole) else 1)

	-- Ground: a thin hot ring in front, a wide green one following it
	local floor = Vector3.new(center.X, 0.2, center.Z)
	local run = 1 - (1 - whole) ^ 2
	local ringPower = if boom then (1 - whole) ^ 1.3 else 0
	hotRing:set(floor, vfx.RingSize * (0.06 + 0.94 * run), 0.35 + 0.9 * (1 - whole), ringPower)
	greenRing:set(floor + Vector3.new(0, -0.05, 0), vfx.RingSize * (0.04 + 0.86 * run), 1 + 3 * (1 - whole), ringPower * 0.5)
	floorGlow:set(origin * Vector3.new(center.X, 0.12, center.Z), 90, if boom then peak else pull * 0.3)

	for index, bolt in bolts do
		-- Each bolt lives for part of the blast, so they overlap instead of blinking together.
		local since = age - bolt.from
		local power = Ease.pulse(since, 0.05, 0.36)
		local shape: any = {
			from = center,
			to = bolt.to,
			rise = 0,
			reach = Ease.outCubic(Ease.span(since, 0, 0.1)),
			jitter = 4,
			seed = index + 60,
			thickness = power,
		}
		bolt.core:draw(shape, t)
		if bolt.glow then
			bolt.glow:draw(shape, t)
		end
		local fork = bolt.core:at(6)
		bolt.branch:draw({
			from = fork,
			to = fork + bolt.fork,
			rise = 0,
			reach = Ease.span(since, 0.05, 0.13),
			jitter = 2,
			seed = index + 80,
			thickness = power,
		}, t)
	end

	local line = if boom then Ease.pulse(age, 0.05, LENGTH) else 0
	flare:set(middle + toward * 14, if line > 0 then 50 + 80 * line else 0, 3 * line)
	light.Brightness = if boom then vfx.Light * (0.15 + 0.85 * peak) else 1.5 * pull
end

function Explosion.close()
	hide()
end

return Explosion
