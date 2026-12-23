--!strict
-- The black room, the circuit-board floor, the lights, and the bloom.

local Lighting = game:GetService("Lighting")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local World = {}

local ROOM = 300
local ROOM_HEIGHT = 170
local FLOOR_REACH = 62 -- circuit lines stop here

type Built = { folder: Folder, heroLights: Part, kicked: { { light: PointLight, base: number } }, effects: { Instance } }
local built: Built? = nil

local function light(parent: Instance, offset: Vector3, color: Color3, brightness: number, range: number): { light: PointLight, base: number }
	local attachment = Instance.new("Attachment")
	attachment.Position = offset
	attachment.Parent = parent
	local point = Instance.new("PointLight")
	point.Color = color
	point.Brightness = brightness
	point.Range = range
	point.Shadows = false
	point.Parent = attachment
	return { light = point, base = brightness }
end

-- Buses of parallel lines that only turn by 45 degrees, ending in round pads.
local function buildCircuit(parent: Instance, low: boolean)
	local random = Random.new(11)
	local origin = Stage.origin()
	local look = Config.Look

	local function strip(a: Vector3, b: Vector3, width: number, y: number, color: Color3)
		local length = (b - a).Magnitude
		if length < 0.05 then
			return
		end
		-- Slightly longer than the gap, so corners join up.
		local p = Make.part("Line", Vector3.new(width, 0.04, length + width * 0.4), color, Enum.Material.Neon)
		local lift = Vector3.new(0, y, 0)
		p.CFrame = origin * CFrame.lookAt((a + b) / 2 + lift, b + lift)
		p.Parent = parent
	end

	-- One bus starts in every cell of a grid, so no area is left bare.
	local across = if low then 6 else 9
	local cell = 96 / across
	for bus = 1, across * across do
		local column, row = (bus - 1) % across, (bus - 1) // across
		local point = Vector3.new(
			(column + random:NextNumber(0.1, 0.9)) * cell - 48,
			0,
			(row + random:NextNumber(0.1, 0.9)) * cell - 54
		)
		local heading = random:NextInteger(0, 7)
		local path = { point }
		for _ = 1, random:NextInteger(2, 4) do
			local angle = heading * math.pi / 4
			point += Vector3.new(math.sin(angle), 0, math.cos(angle)) * random:NextNumber(5, 15)
			table.insert(path, point)
			heading += if random:NextNumber() < 0.5 then 1 else -1
		end

		local lines = random:NextInteger(1, 4)
		local width = random:NextNumber(0.07, 0.24)
		local glow = random:NextNumber(0.3, 1)
		-- Four thin layers, so crossing lines never flicker against each other.
		local y = 0.02 + (bus % 4) * 0.012

		for line = 1, lines do
			local shift = (line - (lines + 1) / 2) * 0.75
			local corners: { Vector3 } = {}
			for i, corner in path do
				local before = if i > 1 then (corner - path[i - 1]).Unit else (path[2] - corner).Unit
				local after = if i < #path then (path[i + 1] - corner).Unit else before
				local along = (before + after).Unit
				-- Push corners out a little further so the lines stay evenly spaced.
				local side = Vector3.new(along.Z, 0, -along.X) / along:Dot(after)
				corners[i] = corner + side * shift
			end
			for i = 1, #corners - 1 do
				local far = ((corners[i] + corners[i + 1]) / 2).Magnitude / FLOOR_REACH
				if far < 1 then
					local strength = glow * (1 - far * far)
					strip(corners[i], corners[i + 1], width, y, look.FloorLine:Lerp(Color3.new(0, 0, 0), 1 - strength))
				end
			end
			local last = corners[#corners]
			if last.Magnitude < FLOOR_REACH * 0.7 then
				local pad = Make.part("Pad", Vector3.new(0.04, 0.7, 0.7), look.FloorLine:Lerp(Color3.new(0, 0, 0), 1 - glow), Enum.Material.Neon)
				pad.Shape = Enum.PartType.Cylinder
				pad.CFrame = origin * CFrame.new(last + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2)
				pad.Parent = parent
			end
		end
	end
end

local function build(low: boolean): Built
	local look = Config.Look
	local origin = Stage.origin()
	local folder = Instance.new("Folder")
	folder.Name = "World"

	-- A closed black box hides the sky and the map completely.
	local black = Color3.new(0, 0, 0)
	local half = ROOM / 2
	local floor = Make.part("Floor", Vector3.new(ROOM, 1, ROOM), look.Floor)
	floor.CFrame = origin * CFrame.new(0, -0.5, 0)
	floor.Parent = folder
	for _, side in { -1, 1 } do
		local a = Make.part("Wall", Vector3.new(1, ROOM_HEIGHT, ROOM), black)
		a.CFrame = origin * CFrame.new(side * half, ROOM_HEIGHT / 2, 0)
		a.Parent = folder
		local b = Make.part("Wall", Vector3.new(ROOM, ROOM_HEIGHT, 1), black)
		b.CFrame = origin * CFrame.new(0, ROOM_HEIGHT / 2, side * half)
		b.Parent = folder
	end
	local ceiling = Make.part("Ceiling", Vector3.new(ROOM, 1, ROOM), black)
	ceiling.CFrame = origin * CFrame.new(0, ROOM_HEIGHT, 0)
	ceiling.Parent = folder

	buildCircuit(folder, low)

	-- Lights that travel with the hero: a soft mint key in front, a green rim behind.
	local heroLights = Make.part("HeroLights", Vector3.one, black)
	heroLights.Transparency = 1
	local key = light(heroLights, Vector3.new(4, 3, -6), look.KeyLight, look.KeyBrightness, 20)
	local rim = light(heroLights, Vector3.new(-3, 4, 5), look.RimLight, look.RimBrightness, 16)
	heroLights.Parent = folder

	-- One light over the targets.
	local rigLight = Make.part("RigLight", Vector3.one, black)
	rigLight.Transparency = 1
	rigLight.CFrame = origin * CFrame.new(0, 9, -13)
	local rigs = light(rigLight, Vector3.zero, look.TargetLight, look.TargetBrightness, 36)
	rigLight.Parent = folder

	local bloom = Instance.new("BloomEffect")
	bloom.Name = "OverrideBloom"
	bloom.Intensity = look.BloomIntensity
	bloom.Size = look.BloomSize
	bloom.Threshold = look.BloomThreshold
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "OverrideGrade"
	grade.Contrast = look.Contrast
	grade.Saturation = look.Saturation
	grade.TintColor = look.Tint

	return { folder = folder, heroLights = heroLights, kicked = { key, rim, rigs }, effects = { bloom, grade } }
end

function World.prepare(low: boolean)
	if not built then
		built = build(low)
	end
end

function World.open(ctx: any)
	World.prepare(ctx.low)
	local set = built :: Built
	set.folder.Parent = ctx.folder
	for _, effect in set.effects do
		effect.Parent = Lighting
	end
end

function World.update(ctx: any, t: number)
	local set = built :: Built
	set.heroLights.CFrame = ctx.hero.root.CFrame
	-- Big hits light up everyone for a moment.
	local kick = 0
	for _, impact in Config.Impacts do
		kick += impact.Strength * Ease.pulse(t - impact.Time, 0.04, 0.55)
	end
	for _, item in set.kicked do
		local wanted = item.base * (1 + Config.VFX.Atmosphere.ImpactKick * kick)
		if item.light.Brightness ~= wanted then
			item.light.Brightness = wanted
		end
	end
end

function World.close()
	if built then
		for _, effect in built.effects do
			effect.Parent = nil
		end
	end
end

return World
