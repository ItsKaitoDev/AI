--!strict
-- The giant skull. It is a stack of horizontal slices. Each slice is a ring of
-- small flat panels covered in characters, and the brightness of every character
-- draws the brow, eye sockets, nose, cheeks and teeth.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Skull = {}

local beats = Config.Beats
local vfx = Config.VFX.Skull
local BOOM = beats.Explosion + Config.VFX.Explosion.PullTime
local HEIGHT = Config.Skull.Height
local PIXELS = 40
local LEAN = math.rad(13) -- tips the face down toward the camera
local GLYPHS = string.split("0123456789ABCDEFXZ#$%*+=?", "")
local EYE = { x = 4.6, v = 0.47 }

-- Half-width of the skull (studs) from the top (0) to the chin (1)
local OUTLINE = {
	{ 0, 3 }, { 0.04, 6 }, { 0.1, 8.5 }, { 0.2, 10.4 }, { 0.32, 11 }, { 0.44, 10.5 },
	{ 0.55, 10.8 }, { 0.62, 10.2 }, { 0.7, 9.2 }, { 0.8, 8.5 }, { 0.9, 7 }, { 1, 4.4 },
}

type Piece = { position: Vector3, rotation: CFrame, slice: number, fling: Vector3, gui: SurfaceGui? }

local folder: Folder? = nil
local parts: { BasePart } = {}
local pieces: { Piece } = {}
local frames: { CFrame } = {}
local cores: { BasePart } = {}
local sliceCount = 0
local slide: { number } = {}
local shownSlice: { boolean } = {}
local glowOf: { number } = {} -- brightness of each slice, 1 is normal
local lastGlow: { number } = {}
local eyes: { any } = {}
local rays: { any } = {}
local floorGlow: any
local lamp: Part
local lampLight: PointLight
local away: CFrame
local lastTick = -1
local random = Random.new(71)

local function halfWidth(v: number): number
	for index = 2, #OUTLINE do
		local a, b = OUTLINE[index - 1], OUTLINE[index]
		if v <= b[1] then
			return a[2] + (b[2] - a[2]) * (v - a[1]) / (b[1] - a[1])
		end
	end
	return OUTLINE[#OUTLINE][2]
end

-- How bright the surface is at x studs from the middle and v of the way down.
local function shade(x: number, v: number): number
	local side = math.abs(x)

	-- Eye sockets, slanted down toward the nose
	local ex = (side - EYE.x) / 3.5
	local ey = (v - EYE.v + (side - EYE.x) * 0.017) / 0.078
	local eye = ex * ex + ey * ey
	if eye < 1 then
		return 0
	elseif eye < 1.75 and ey < 0 then
		return 1 -- heavy brow
	elseif eye < 1.25 then
		return 0.5
	end
	-- A dark crease above the brow makes it stand out
	if eye < 2.3 and ey < 0 then
		return 0.12
	end

	-- Nose: a wedge, wider at the bottom
	if v > 0.575 and v < 0.665 then
		local half = 0.4 + (v - 0.575) / 0.09 * 1.7
		if side < half then
			return if side < 0.22 then 0.35 else 0
		elseif side < half + 0.5 then
			return 0.9
		end
	end

	-- Grin: two rows of teeth that curve up at the corners
	local g = v + side * side * 0.0013
	if side < 8.3 and g > 0.7 and g < 0.91 then
		-- Dark around the teeth and between the two rows
		if g < 0.715 or g > 0.895 or side > 7.8 or (g > 0.793 and g < 0.822) then
			return 0
		end
		return if side % 1.35 < 0.3 then 0 else 1
	end

	-- Hollow cheeks
	local cx, cy = (side - 8.3) / 1.6, (v - 0.665) / 0.04
	if cx * cx + cy * cy < 1 then
		return 0.1
	end

	-- Plain bone: even and dim, with bright cheekbones and a bright rim
	local rim = math.max(side / halfWidth(v), 1 - v / 0.1)
	local bone = vfx.Bone + vfx.Rim * math.clamp(rim, 0, 1) ^ 7
	if v > 0.53 and v < 0.62 and side > 4 then
		bone += 0.3
	end
	return math.min(bone, 1)
end

local function rowText(columns: number, x1: number, x2: number, v: number): (string, number)
	local text = table.create(columns)
	local total = 0
	for column = 1, columns do
		local s = shade(x1 + (x2 - x1) * (column - 0.5) / columns, v)
		total += s
		local lit = s * random:NextNumber(0.65, 1)
		local r = if s >= 0.95 then 130 * lit else 0
		text[column] = string.format('<font color="rgb(%d,%d,%d)">%s</font>', r, 255 * lit, 125 * lit, GLYPHS[random:NextInteger(1, #GLYPHS)])
	end
	return table.concat(text), total / columns
end

local function add(part: BasePart, position: Vector3, rotation: CFrame, slice: number, gui: SurfaceGui?)
	table.insert(parts, part)
	table.insert(pieces, {
		position = position,
		rotation = rotation,
		slice = slice,
		gui = gui,
		fling = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.6, 1), random:NextNumber(0, 1)) * 40,
	})
end

function Skull.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Skull"
	folder = created
	away = CFrame.new(Config.SetOrigin - Vector3.new(0, 60, 0))

	sliceCount = if low then 16 else 25
	local rows = 2
	local tall = HEIGHT / sliceCount
	local widest = if low then 4.4 else 3
	local textSize = math.floor(tall / rows * PIXELS)

	for slice = 1, sliceCount do
		slide[slice], shownSlice[slice] = 0, false
		local v = (slice - 0.5) / sliceCount
		local y = (0.5 - v) * HEIGHT
		local across = halfWidth(v)
		local deep = across * 0.8

		-- A black block inside, so nothing behind shows through the eyes and nose
		local core = Make.part("Core", Vector3.new(across * 1.5, tall, deep * 0.9), Color3.new(0, 0, 0), Enum.Material.Neon)
		core.CFrame = away
		core.Parent = created
		table.insert(cores, core)
		add(core, Vector3.new(0, y, 0), CFrame.identity, slice)

		local count = math.clamp(math.ceil(across * 2.3 / widest), 2, 9)
		local function point(step: number): Vector3
			local angle = math.rad(-78 + 156 * step / count)
			return Vector3.new(math.sin(angle) * across, y, math.cos(angle) * deep)
		end
		for step = 1, count do
			local a, b = point(step - 1), point(step)
			local width = (b - a).Magnitude
			local columns = math.max(math.floor(width * PIXELS / (textSize * 0.52)), 1)
			local lines, light = {}, 0
			for row = 1, rows do
				local text, average = rowText(columns, a.X, b.X, (slice - 1 + (row - 0.5) / rows) / sliceCount)
				lines[row] = text
				light += average / rows
			end
			if light > 0.03 then
				-- A faint green body behind the characters
				local panel = Make.part("Bone", Vector3.new(width, tall * 0.97, 0.3), Color3.fromRGB(0, 36 * light, 18 * light), Enum.Material.Neon)
				panel.CFrame = away
				local gui = Instance.new("SurfaceGui")
				gui.Face = Enum.NormalId.Front
				gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				gui.PixelsPerStud = PIXELS
				gui.LightInfluence = 0
				gui.Brightness = 0
				gui.Parent = panel
				for row, text in lines do
					local label = Instance.new("TextLabel")
					label.BackgroundTransparency = 1
					label.Position = UDim2.fromScale(0, (row - 1) / rows)
					label.Size = UDim2.fromScale(1, 1 / rows)
					label.Font = Enum.Font.Code
					label.TextSize = textSize
					label.TextColor3 = Color3.new(1, 1, 1)
					label.RichText = true
					label.Text = text
					label.Parent = gui
				end
				panel.Parent = created
				local middle = (a + b) / 2
				local outward = Vector3.new(-(b - a).Z, 0, (b - a).X).Unit
				add(panel, middle, CFrame.lookAt(Vector3.zero, outward), slice, gui)
			end
		end
	end

	eyes = { Flare.new(created, true), Flare.new(created, true) }
	-- One long thin ray through each eye
	rays = { Flare.ray(created, 9), Flare.ray(created, -5) }
	floorGlow = Glow.floor(created, false, not low)
	lamp = Make.part("SkullLight", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = Config.Look.Green
	glow.Brightness = 3
	glow.Range = 45
	glow.Shadows = false
	glow.Parent = lamp
	lampLight = glow
	lamp.Parent = created
end

function Skull.open(ctx: any)
	Skull.prepare(ctx.low)
	lastTick = -1
	table.clear(lastGlow)
end

-- Where the skull's middle is, facing the hero
function Skull.frame(): CFrame
	return Stage.origin() * CFrame.new(Config.Skull.Center) * CFrame.Angles(LEAN, 0, 0)
end

local function updateSlices(t: number)
	-- Arrival: top slice first, each sliding in from alternating sides
	local spacing = (beats.SkullAwakens - 0.2 - beats.SkullForms) / sliceCount

	-- Glitch bursts: bands of slices jump sideways, then settle
	local burst = 0
	for _, start in Config.Skull.Glitches do
		local age = t - start
		if age >= 0 and age < 0.28 then
			burst = 1 - Ease.inQuad(age / 0.28)
		end
	end
	local tick = math.floor(t * 18)
	local jump = tick ~= lastTick
	lastTick = tick
	local band = 0
	for slice = 1, sliceCount do
		local start = beats.SkullForms + (slice - 1) * spacing
		shownSlice[slice] = t >= start
		local arriving = 1 - Ease.outCubic(Ease.span(t, start, start + 0.18))
		-- Fades in, shines as it lands, then settles
		glowOf[slice] = Ease.outCubic(Ease.span(t, start, start + 0.08)) + 1.4 * Ease.pulse(t - start, 0.07, 0.3) + burst * 0.35
		if burst > 0 then
			if jump then
				if slice == 1 or random:NextNumber() < 0.45 then
					band = if random:NextNumber() < 0.6 then random:NextNumber(-3.2, 3.2) else 0
				end
				slide[slice] = band * burst
			end
		elseif arriving > 0 then
			slide[slice] = arriving * (if slice % 2 == 0 then 7 else -7)
		else
			-- A slight ragged offset at rest, always moving a little
			slide[slice] = math.noise(slice * 0.83, t * 0.6, 3) * 0.35
		end
	end
end

function Skull.update(_ctx: any, t: number)
	local gone = beats.Explosion + 0.45
	local active = t >= beats.SkullForms and t < gone
	Stage.show(folder :: Folder, active)
	if not active then
		Skull.close()
		return
	end
	updateSlices(t)

	-- Swelling pushes the pieces apart, so light leaks out through the cracks.
	local swell = Ease.inQuad(Ease.span(t, beats.SkullSwell, beats.Snap))
	-- Just before the blast it is sucked inward.
	local pull = Ease.inQuad(Ease.span(t, beats.Explosion, BOOM))
	local scale = (1 + 0.14 * swell) * (1 - Config.VFX.Explosion.PullAmount * pull)
	local coreColor = Color3.new(0, 0, 0):Lerp(Config.Look.Green, swell * 0.4)
	for _, core in cores do
		if core.Color ~= coreColor then
			core.Color = coreColor
		end
	end

	local base = Skull.frame()
	local blast = math.max(t - BOOM, 0)
	local dim = 1 - Ease.span(blast, 0, gone - BOOM)
	for index, piece in pieces do
		-- The black blocks go first, so they never cover the blast.
		if blast > 0 and not piece.gui then
			frames[index] = away
			continue
		end
		local gui = piece.gui
		if gui then
			local glow = math.floor(glowOf[piece.slice] * (1 + swell * 0.5) * dim * 20 + 0.5) / 20
			if glow ~= lastGlow[index] then
				lastGlow[index] = glow
				gui.Brightness = vfx.TextGlow * glow
				Make.fade(parts[index] :: BasePart, 1 - glow)
			end
		end
		if shownSlice[piece.slice] then
			local position = piece.position * scale + Vector3.new(slide[piece.slice], 0, 0)
			local rotation = piece.rotation
			if blast > 0 then
				position = position * (1 + blast * 3) + piece.fling * blast
				rotation *= CFrame.Angles(blast * piece.fling.X * 0.2, blast * piece.fling.Y * 0.2, 0)
			end
			frames[index] = base * CFrame.new(position) * rotation
		else
			frames[index] = away
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	-- Star eyes: ignite big with the impact, settle, then flare again before the cut
	local age = t - Config.Skull.EyesAt
	local size = 0
	local lit = 0
	if age >= 0 and blast == 0 then
		lit = Ease.outCubic(math.min(age / 0.08, 1)) * (1 - pull)
		size = lit * (vfx.EyeSize + 11 * math.exp(-age * 7) + math.sin(t * 5) * 0.3 + swell * 4)
	end
	local shine = 1 + 1.2 * math.exp(-math.max(age, 0) * 6)
	local y = (0.5 - EYE.v) * HEIGHT * scale
	for side, eye in eyes do
		local x = EYE.x * (if side == 1 then -1 else 1) * scale
		local spot = base * Vector3.new(x + (slide[math.ceil(EYE.v * sliceCount)] or 0), y, 9 * scale)
		eye:set(spot, size, size)
		local length = lit * vfx.RaySize * shine * 0.6
		rays[side]:set(spot, length, length)
	end
	lamp.CFrame = if size > 0 then base * CFrame.new(0, -4, 16) else away
	lampLight.Brightness = 3 * lit * shine
	-- Green light pools on the floor as it builds, and brightens when the eyes open.
	local built = Ease.inOut(Ease.span(t, beats.SkullForms, beats.SkullAwakens))
	local under = Config.Skull.Center
	floorGlow:set(
		Stage.origin() * Vector3.new(under.X, 0.13, under.Z + 9),
		44,
		vfx.FloorGlow * (0.45 * built + 0.4 * lit * shine) * dim * (1 - pull)
	)
end

function Skull.close()
	for side, eye in eyes do
		eye:hide()
		rays[side]:hide()
	end
	if floorGlow then
		floorGlow:hide()
	end
end

return Skull
