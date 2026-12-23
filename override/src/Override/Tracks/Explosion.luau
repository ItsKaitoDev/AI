--!strict
-- EXPLOSION: white core, expanding dome, ground ring, radial streaks,
-- lightning and square debris.

local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Explosion = {}

local beats = Config.Beats
local RING_AREA = 110 -- studs across
local GRAVITY = 30

type Shard = {
	direction: Vector3,
	speed: number,
	start: number,
	born: number, -- seconds after the blast
	spin: Vector3?, -- tumbling debris
	spike: number?, -- length, for the white spikes that stick out of the core
}

local folder: Folder? = nil
local core: Part, shell: Part, dome: Part, ring: Frame, ringStroke: UIStroke, lamp: Part, light: PointLight
local flare: any
local parts: { BasePart } = {}
local shards: { Shard } = {}
local frames: { CFrame } = {}
local bolts: { any } = {}
local boltEnds: { Vector3 } = {}
local random = Random.new(97)
local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 60, 0))

local function direction(lowest: number): Vector3
	local angle = random:NextNumber(0, math.pi * 2)
	local up = random:NextNumber(lowest, 1)
	local flat = math.sqrt(1 - up * up)
	return Vector3.new(math.cos(angle) * flat, up, math.sin(angle) * flat)
end

local function ball(name: string, color: Color3, material: Enum.Material, transparency: number): Part
	local p = Make.part(name, Vector3.one, color, material)
	p.Shape = Enum.PartType.Ball
	p.Transparency = transparency
	p.CFrame = Stage.origin() * CFrame.new(Config.Skull.Center)
	return p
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

	core = ball("Core", Color3.fromRGB(235, 255, 242), Enum.Material.Neon, 0)
	shell = ball("Shell", look.Green, Enum.Material.Neon, 0.7)
	dome = ball("Dome", look.Green, Enum.Material.ForceField, 0) -- bright edge, clear middle
	core.Parent, shell.Parent, dome.Parent = created, created, created

	-- The ring is one circle drawn on an invisible sheet just above the floor.
	local sheet = Make.part("RingSheet", Vector3.new(RING_AREA, 0.05, RING_AREA), Color3.new(0, 0, 0))
	sheet.Transparency = 1
	sheet.CFrame = Stage.origin() * CFrame.new(center.X, 0.2, center.Z)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 10
	gui.LightInfluence = 0
	gui.Brightness = 4
	gui.Parent = sheet
	ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.BackgroundTransparency = 1
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = ring
	ringStroke = Instance.new("UIStroke")
	ringStroke.Color = look.Hot
	ringStroke.Parent = ring
	ring.Parent = gui
	sheet.Parent = created

	-- Thick spikes make the core a ragged burst instead of a smooth ball.
	for _ = 1, if low then 26 else 64 do
		local length = random:NextNumber(14, 32)
		local part = Make.part("Spike", Vector3.new(random:NextNumber(0.3, 1.3), random:NextNumber(0.3, 1.3), length), Color3.fromRGB(225, 255, 236), Enum.Material.Neon)
		part.Parent = created
		table.insert(parts, part)
		table.insert(shards, { direction = direction(-0.8), speed = 0, start = 0, born = 0, spike = length })
	end
	for index = 1, if low then 40 else 150 do
		local color = if index % 3 == 0 then look.Hot else look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.4))
		local part = Make.part("Ray", Vector3.new(random:NextNumber(0.1, 0.35), 0.1, random:NextNumber(10, 30)), color, Enum.Material.Neon)
		part.Parent = created
		table.insert(parts, part)
		table.insert(shards, { direction = direction(-0.35), speed = random:NextNumber(70, 160), start = random:NextNumber(4, 12), born = random:NextNumber(0, 0.45) })
	end
	for index = 1, if low then 30 else 95 do
		local size = random:NextNumber(0.3, 1.5)
		local color = if index % 5 == 0 then look.Hot else look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.6))
		local part = Make.part("Debris", Vector3.new(size * random:NextNumber(1, 2.4), size, size * 0.3), color, Enum.Material.Neon)
		part.Parent = created
		table.insert(parts, part)
		table.insert(shards, {
			direction = direction(-0.2),
			speed = random:NextNumber(22, 75),
			spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7)),
			start = random:NextNumber(3, 9),
			born = 0,
		})
	end
	for index = 1, if low then 4 else 9 do
		bolts[index] = Bolt.new(created, 9, 0.35, look.Hot, 0)
		boltEnds[index] = center + direction(-0.3) * random:NextNumber(22, 34)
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
	flare:hide()
	for _, bolt in bolts do
		bolt:hide()
	end
end

function Explosion.update(_ctx: any, t: number)
	local active = t >= beats.Explosion and t < beats.Army
	Stage.show(folder :: Folder, active)
	if not active then
		hide()
		return
	end
	local origin = Stage.origin()
	local center = Config.Skull.Center
	local age = t - beats.Explosion
	local whole = Ease.span(t, beats.Explosion, beats.Army)

	local pop = Ease.outCubic(math.min(age / 0.22, 1))
	core.Size = Vector3.one * (4 + 21 * pop) * (1 - whole * 0.35)
	core.Transparency = Ease.span(whole, 0.6, 1) * 0.85
	-- The shell fills the dome with a soft glow that thins out.
	shell.Transparency = 0.7 + 0.28 * whole
	local spread = Ease.outCubic(math.min(age / 0.4, 1))
	local wide = 10 + 56 * spread + 6 * whole
	dome.Size = Vector3.one * wide
	shell.Size = Vector3.one * wide * 0.96
	dome.Transparency = Ease.span(whole, 0.6, 1) * 0.8

	local across = (8 + 96 * Ease.outCubic(whole)) / RING_AREA
	ring.Size = UDim2.fromScale(across, across)
	ringStroke.Thickness = 5 + 16 * (1 - whole)
	ringStroke.Transparency = whole * whole

	for index, shard in shards do
		local life = age - shard.born
		if life < 0 then
			frames[index] = away
			continue
		end
		if shard.spike then
			-- Shoots out with the pop, then slowly sinks back into the core
			local out = shard.spike * (0.5 * pop - 0.45 * Ease.inQuad(whole))
			local tip = center + shard.direction * out
			frames[index] = origin * CFrame.lookAt(tip, tip + shard.direction)
			continue
		end
		-- Fast at first, then drag takes over
		local distance = shard.start + shard.speed * (1 - math.exp(-life * 2.6)) / 2.6 * 1.6
		local position = center + shard.direction * distance
		if shard.spin then
			position -= Vector3.new(0, GRAVITY * age * age / 2, 0)
			local spin = shard.spin * age
			frames[index] = origin * CFrame.new(position) * CFrame.Angles(spin.X, spin.Y, spin.Z)
		else
			frames[index] = origin * CFrame.lookAt(position, position + shard.direction)
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	for index, bolt in bolts do
		-- Each bolt lives for part of the blast, so they overlap instead of blinking together.
		local from = (index % 3) * 0.12
		bolt:draw({
			from = center,
			to = boltEnds[index],
			rise = 0,
			reach = if age >= from then Ease.outCubic(math.min((age - from) / 0.12, 1)) else 0,
			jitter = 4,
			seed = index + 60,
			thickness = 1 - Ease.span(age, from + 0.15, from + 0.5),
		}, t)
	end
	flare:set(origin * (center + Vector3.new(0, 0, 14)), 130 * (1 - whole * 0.5), 9 * (1 - whole))
	light.Brightness = 7 * (1 - whole)
end

function Explosion.close()
	hide()
end

return Explosion
