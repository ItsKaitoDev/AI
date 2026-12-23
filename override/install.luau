-- OVERRIDE installer. Paste all of this into the Studio Command Bar and press Enter.
local function make(class, name, parent, source)
	local item = Instance.new(class)
	item.Name = name
	if source then item.Source = source end
	item.Parent = parent
	return item
end
local function put(item, parent)
	local old = parent:FindFirstChild(item.Name)
	if old then old:Destroy() end
	item.Parent = parent
end
local package = make("Folder", "Override", nil)
local tracks = make("Folder", "Tracks", package)
local made = {}
made.Config = make("ModuleScript", "Config", package, [==[
--!strict
-- Every number and asset ID you are likely to change lives here.

local Config = {}

Config.ActivateKey = Enum.KeyCode.V
Config.PillText = "Override  V"
Config.PillBottomOffset = 20 -- pixels above the bottom of the screen

Config.Duration = 15.6
Config.Cooldown = 20 -- seconds, counted from activation

-- The set is built around this point, only on the screen of the player who activated it.
-- The hero stands here facing -Z. Move it if your map reaches this far up.
Config.SetOrigin = Vector3.new(0, 6000, 0)

-- TESTING ---------------------------------------------------------------------
-- Turn ShowReadout off before you publish.
Config.Debug = {
	ShowReadout = true, -- clock and shot name, top left
	TimeScale = 1, -- 0.25 plays the whole scene in slow motion
	StartAt = 0, -- jump straight to a moment, e.g. 8.4 for the skull
}

-- LOOK ------------------------------------------------------------------------
-- "Auto" uses Low on phones and tablets, High everywhere else.
Config.Quality = "Auto" -- "Auto", "High" or "Low"

Config.Look = {
	Green = Color3.fromRGB(0, 255, 110),
	Floor = Color3.fromRGB(4, 9, 6),
	FloorLine = Color3.fromRGB(0, 150, 62), -- brightest a floor line gets

	-- Light on you and the dummies. The set itself is black, so it stays dark.
	Ambient = Color3.fromRGB(58, 104, 82),
	KeyLight = Color3.fromRGB(120, 255, 185),
	KeyBrightness = 1.6,
	RimLight = Color3.fromRGB(0, 255, 110),
	RimBrightness = 2.2,
	DummyLight = Color3.fromRGB(165, 255, 150),
	DummyBrightness = 1.4,

	-- Glow. A lower threshold makes more things glow.
	BloomIntensity = 0.8,
	BloomSize = 30,
	BloomThreshold = 1.1,
	Contrast = 0.15,
	Saturation = 0.12,
	Tint = Color3.fromRGB(228, 255, 238),

	-- Falling code
	RainBrightness = 1.6,
	RainSlowest = 5, -- studs per second
	RainFastest = 20,
}

-- LAYOUT (studs) --------------------------------------------------------------
Config.Dummies = {
	Count = 5,
	Distance = 25,
	SpacingDegrees = 15,
}
Config.Skull = {
	Center = Vector3.new(0, 17, -38),
	Height = 30,
}

-- TIMELINE (seconds from activation) ------------------------------------------
Config.Beats = {
	Hack = 0,
	Dive = 2.5,
	Traces = 2.9,
	Takeover = 4.4,
	Charge = 5.2,
	Pull = 5.6,
	Collapse = 6.6,
	SkullForms = 7.6,
	SkullAwakens = 8.4,
	SkullSwell = 10.0,
	Snap = 10.4,
	Explosion = 10.9,
	Army = 11.7,
	Pose = 13.7,
	Shutoff = 15.3,
}
Config.TakeoverStep = 0.16 -- delay between one dummy being hit and the next
Config.ArmyFirst = 11.9 -- first dummy appears behind you
Config.ArmyStep = 0.28

-- Camera shake. Strength 1 is about half a stud; Fade is how fast it dies away.
Config.Impacts = {
	{ Time = 2.7, Strength = 0.5, Fade = 6 },
	{ Time = 8.5, Strength = 0.9, Fade = 4 },
	{ Time = 11.0, Strength = 1.2, Fade = 4 },
	{ Time = 13.7, Strength = 0.4, Fade = 6 },
}

-- Single flashes that fade out. Keep them seconds apart so nothing strobes.
Config.Flashes = {
	{ Time = 2.5, Fade = 0.35, Peak = 0.9, Color = Color3.fromRGB(120, 255, 170) },
	{ Time = 10.9, Fade = 0.45, Peak = 0.7, Color = Color3.fromRGB(225, 255, 235) },
	{ Time = 13.7, Fade = 0.4, Peak = 0.5, Color = Color3.fromRGB(0, 255, 110) },
}

-- ASSETS YOU SUPPLY -----------------------------------------------------------
-- Not used until pass 5. Leave "" until you have one: blank entries are skipped.
-- Format: "rbxassetid://1234567890"
Config.Sounds = {
	Hum = "", -- 0.0   low looping hum
	KeyClick = "", -- 0.0   one key press
	DiveHit = "", -- 2.7   big hit
	Glitch = "", -- 4.4 and 6.6   glitch noise
	SkullHit = "", -- 8.5   big hit
	Explosion = "", -- 11.0  big hit
	PoseHit = "", -- 13.7  big hit
	PowerDown = "", -- 15.3  old TV switching off
}

return Config
]==])
made.Ease = make("ModuleScript", "Ease", package, [==[
--!strict
local Ease = {}

-- 0 before `from`, 1 after `to`, straight line in between.
function Ease.span(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end

function Ease.mix(a: any, b: any, u: number): any
	return a + (b - a) * u
end

function Ease.inOut(u: number): number
	return u * u * (3 - 2 * u)
end

function Ease.inQuad(u: number): number
	return u * u
end

function Ease.outCubic(u: number): number
	return 1 - (1 - u) ^ 3
end

return Ease
]==])
made.Snapshot = make("ModuleScript", "Snapshot", package, [==[
--!strict
-- Remembers the original value of every property the scene changes.
-- If the game itself changes one mid-scene (a day/night script, for example),
-- the game's newer value is what gets restored.

type Record = { instance: any, property: string, original: any, applied: any }

local Snapshot = {}
Snapshot.__index = Snapshot

function Snapshot.new()
	return setmetatable({
		order = {} :: { Record },
		lookup = {} :: { [any]: { [string]: Record } },
	}, Snapshot)
end

local function apply(record: Record, value: any)
	record.instance[record.property] = value
	-- Read it back: Roblox may round what we wrote.
	record.applied = record.instance[record.property]
end

function Snapshot.set(self: any, instance: any, property: string, value: any)
	local properties = self.lookup[instance]
	if not properties then
		properties = {}
		self.lookup[instance] = properties
	end

	local record: Record = properties[property]
	local current = instance[property]
	if not record then
		record = { instance = instance, property = property, original = current, applied = current }
		properties[property] = record
		table.insert(self.order, record)
	elseif current ~= record.applied then
		record.original = current
	end
	apply(record, value)
end

-- Call every frame: re-applies anything the game changed underneath us.
function Snapshot.hold(self: any)
	for _, record in self.order do
		local current = record.instance[record.property]
		if current ~= record.applied then
			local wanted = record.applied
			record.original = current
			apply(record, wanted)
		end
	end
end

function Snapshot.restore(self: any)
	for index = #self.order, 1, -1 do
		local record = self.order[index]
		pcall(function()
			if record.instance[record.property] == record.applied then
				record.instance[record.property] = record.original
			end
		end)
	end
	table.clear(self.order)
	table.clear(self.lookup)
end

return Snapshot
]==])
made.Make = make("ModuleScript", "Make", package, [==[
--!strict
-- Shared helper for scenery parts: anchored, no collisions, no shadows.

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

return Make
]==])
made.Shots = make("ModuleScript", "Shots", package, [==[
--!strict
-- The camera, as keyframes measured from the reference stills.
--
-- Each key is { time, X, Y, Z, yaw, pitch, FOV, roll }.
-- The hero stands at 0,0,0 facing -Z; +X is the hero's right; Y is height above
-- the floor. Yaw 0 looks the way the hero faces, 90 looks to the hero's left and
-- 180 looks back at the hero. Positive pitch looks up.
-- The camera glides smoothly through the keys, then cuts to the next shot.

local Config = require(script.Parent.Config)

export type Key = { number }
export type Shot = {
	name: string,
	start: number,
	flow: boolean?, -- true: already moving at the cut, instead of easing in and out
	keys: { Key },
}

local Shots = {}

-- Circles the camera past the dummies, keeping the one being hit in frame.
local function takeoverKeys(): { Key }
	local keys = {}
	local first, last = Config.Beats.Takeover, Config.Beats.Charge
	for step = 0, 4 do
		local t = first + (last - first) * step / 4
		-- Half a step after a dummy is hit, it is the one in the middle of the frame.
		local hit = (t - first) / Config.TakeoverStep - 0.5
		local angle = (hit - (Config.Dummies.Count - 1) / 2) * Config.Dummies.SpacingDegrees
		local around = math.rad(angle - 13.6)
		table.insert(keys, { t, math.sin(around) * 17.5, 3, -math.cos(around) * 17.5, -33 - angle, -4, 50, 0 })
	end
	return keys
end

-- headY is the height of this avatar's head, so tall and short avatars both frame well.
function Shots.build(headY: number, heroWalk: number): { Shot }
	local beats = Config.Beats
	local s = headY / 4.5
	local skull = Config.Skull.Center

	-- For shots framed on the hero: scale the camera's position with the avatar.
	local function scaled(keys: { Key }): { Key }
		for _, key in keys do
			key[2] *= s
			key[3] *= s
			key[4] *= s
		end
		return keys
	end
	local function towardSkull(t: number, y: number, z: number, fov: number): Key
		return { t, 0, y, z, 0, math.deg(math.atan2(skull.Y - y, z - skull.Z)), fov, 0 }
	end

	return {
		{
			name = "HACK",
			start = beats.Hack,
			keys = scaled({
				{ 0.0, 6.0, 4.9, 1.0, 80, -10, 50, 0 },
				{ 0.4, 5.5, 5.0, 0.7, 77, -12, 50, 0 },
				{ 1.1, 2.8, 5.5, 0.0, 62, -28, 50, 0 },
				{ 1.7, 0.2, 5.4, -1.5, 40, -17, 50, 0 },
				{ 2.3, -3.1, 3.9, -2.9, 25, -1, 50, 0 },
				{ 2.5, -3.3, 3.8, -3.4, 22, 0, 50, 0 },
			}),
		},
		{
			name = "DIVE",
			start = beats.Dive,
			flow = true,
			keys = {
				{ 2.5, 0.5, 14, -1.2, -4, -68, 60, 0 },
				{ 2.75, 0.6, 7, -1.2, -14, -28, 66, 0 },
				{ 2.9, 0.6, 4.8, -1.2, -16, -17, 70, 0 },
			},
		},
		{
			name = "TRACES",
			start = beats.Traces,
			flow = true,
			keys = {
				{ 2.9, 0.6, 4.8, -1.2, -16, -17, 70, 0 },
				{ 3.1, 0.6, 4.0, -1.8, -15.5, -14, 72, 0 },
				{ 3.8, -0.8, 1.75, -11, 4.3, -13.5, 80, 4.8 },
				{ 4.4, -2.5, 1.2, -16, 14, -3, 84, 2 },
			},
		},
		{
			name = "TAKEOVER",
			start = beats.Takeover,
			flow = true,
			keys = takeoverKeys(),
		},
		{
			name = "CHARGE",
			start = beats.Charge,
			keys = scaled({
				{ 5.2, 7.2, 1.4, -5.0, 124.5, 8, 45, 0 },
				{ 5.6, 6.8, 1.5, -4.7, 124, 8, 45, 0 },
			}),
		},
		{
			name = "PULL",
			start = beats.Pull,
			keys = scaled({
				{ 5.6, 6.8, 1.5, -4.7, 124, 8, 45, 0 },
				{ 5.8, 6.7, 1.6, -4.0, 116, 9, 46, 0 },
				{ 6.2, 7.4, 1.9, 1.2, 60, 12, 55, 0 },
				{ 6.6, 7.7, 2.0, 2.4, 54, 13, 56, 0 },
			}),
		},
		{
			name = "COLLAPSE",
			start = beats.Collapse,
			flow = true,
			keys = scaled({
				{ 6.6, 2.1, 4.7, 9.0, 0, 11, 60, 0 },
				{ 7.2, 1.7, 4.5, 8.0, 0, 13, 60, 0 },
				{ 7.6, -0.3, 3.4, 6.9, 0, 19, 60, 0 },
			}),
		},
		{
			name = "SKULL FORMS",
			start = beats.SkullForms,
			flow = true,
			keys = scaled({
				{ 7.6, -0.3, 3.4, 6.9, 0, 19, 60, 0 },
				{ 7.8, -1.0, 3.0, 6.4, 0, 22, 60, 0 },
				{ 8.4, -1.3, 2.8, 6.0, 0, 22.5, 60, 0 },
			}),
		},
		{
			name = "SKULL AWAKENS",
			start = beats.SkullAwakens,
			keys = {
				towardSkull(8.4, 4.5, -1.5, 62),
				towardSkull(9.4, 5, -3.2, 60),
				towardSkull(10.4, 6, -7, 57),
			},
		},
		{
			name = "SNAP",
			start = beats.Snap,
			keys = scaled({
				{ 10.4, 0.45, 4.2, -4.8, -173.5, -2.5, 45, 0 },
				{ 10.9, 0.4, 4.2, -4.3, -173.5, -2.5, 45, 0 },
			}),
		},
		{
			name = "EXPLOSION",
			start = beats.Explosion,
			flow = true,
			keys = scaled({
				{ 10.9, 2.5, 1.0, 8.2, 0, 24, 64, 0 },
				{ 11.1, 2.7, 1.0, 9.3, 0, 24, 70, 0 },
				{ 11.7, 2.9, 1.0, 10.6, 0, 23, 72, 0 },
			}),
		},
		{
			name = "ARMY",
			start = beats.Army,
			keys = {
				{ 11.7, -1.3, 3 * s, heroWalk - 10.6, -173, 0, 50, 0 },
				{ 13.7, -1.3, 3 * s, heroWalk - 9.2, -173, 0, 50, 0 },
			},
		},
		{
			name = "POSE",
			start = beats.Pose,
			keys = {
				{ 13.7, -2.6, 1, heroWalk - 11.4, -167, 8.6, 50, 0 },
				{ 14.1, -2.8, 1, heroWalk - 11.2, -166, 8.6, 50, 0 },
				{ 15.3, -3.9, 1.1, heroWalk - 10.5, -160, 8.6, 50, 0 },
			},
		},
		{
			name = "SHUTOFF",
			start = beats.Shutoff,
			keys = {
				{ 15.3, -5.6, 3.7 * s, heroWalk - 3.0, -115, 0, 50, 0 },
				{ 15.6, -5.4, 3.7 * s, heroWalk - 2.9, -115, 0, 50, 0 },
			},
		},
	}
end

function Shots.find(shots: { Shot }, t: number): Shot
	local current = shots[1]
	for _, shot in shots do
		if t >= shot.start then
			current = shot
		end
	end
	return current
end

-- Smooth curve through column `column` of the keys.
local function follow(shot: Shot, t: number, column: number): number
	local keys = shot.keys
	local last = #keys
	t = math.clamp(t, keys[1][1], keys[last][1])
	local i = 1
	while i < last - 1 and t > keys[i + 1][1] do
		i += 1
	end

	local function slope(index: number): number
		if (index == 1 or index == last) and not shot.flow then
			return 0
		end
		local a = keys[math.max(index - 1, 1)]
		local b = keys[math.min(index + 1, last)]
		return (b[column] - a[column]) / (b[1] - a[1])
	end

	local a, b = keys[i], keys[i + 1]
	local length = b[1] - a[1]
	local u = (t - a[1]) / length
	local u2, u3 = u * u, u * u * u
	return (2 * u3 - 3 * u2 + 1) * a[column]
		+ (u3 - 2 * u2 + u) * length * slope(i)
		+ (3 * u2 - 2 * u3) * b[column]
		+ (u3 - u2) * length * slope(i + 1)
end

function Shots.sample(shot: Shot, t: number): (CFrame, number)
	local position = Vector3.new(follow(shot, t, 2), follow(shot, t, 3), follow(shot, t, 4))
	local view = CFrame.new(position)
		* CFrame.Angles(0, math.rad(follow(shot, t, 5)), 0)
		* CFrame.Angles(math.rad(follow(shot, t, 6)), 0, 0)
		* CFrame.Angles(0, 0, math.rad(follow(shot, t, 8)))
	return view, follow(shot, t, 7)
end

-- Shake is worked out from the clock alone, so it looks the same at any frame rate.
function Shots.shake(t: number): CFrame
	local amount = 0
	for _, impact in Config.Impacts do
		local age = t - impact.Time
		if age >= 0 then
			amount += impact.Strength * math.exp(-age * impact.Fade)
		end
	end
	if amount < 0.005 then
		return CFrame.identity
	end
	local function noise(seed: number): number
		return math.noise(t * 14, seed) * amount
	end
	return CFrame.new(noise(1.5) * 0.5, noise(2.5) * 0.5, 0)
		* CFrame.Angles(noise(3.5) * 0.05, noise(4.5) * 0.05, noise(5.5) * 0.06)
end

return Shots
]==])
made.Stage = make("ModuleScript", "Stage", package, [==[
--!strict
-- Builds the actors: a local copy of your avatar and five R6 dummies.
-- Your real character never leaves its place on the map.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)

local Stage = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
	colors: { [BasePart]: Color3 }, -- original part colors (dummies only)
}

local folder: Folder? = nil
local dummies: { Actor } = {}

local function makeDummy(index: number): Actor
	local model = Instance.new("Model")
	model.Name = "Rig" .. index

	local yellow = Color3.fromRGB(245, 205, 48)
	local brown = Color3.fromRGB(170, 85, 40)
	local gray = Color3.fromRGB(163, 162, 165)
	local colors: { [BasePart]: Color3 } = {}

	local function part(name: string, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		colors[p] = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.Parent = model
		return p
	end

	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), gray)
	root.Transparency = 1
	root.Anchored = true
	local torso = part("Torso", Vector3.new(2, 2, 1), brown)
	local head = part("Head", Vector3.new(2, 1, 1), yellow)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	mesh.Parent = head

	local function joint(name: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = a
		motor.Part1 = b
		motor.C0 = c0
		motor.C1 = c1
		motor.Parent = a
	end

	-- Standard R6 joints, so ordinary R6 animations will play on these rigs.
	local limb = Vector3.new(1, 2, 1)
	local flip = CFrame.Angles(-math.pi / 2, 0, math.pi)
	local right = CFrame.Angles(0, math.pi / 2, 0)
	local left = CFrame.Angles(0, -math.pi / 2, 0)
	joint("RootJoint", root, torso, flip, flip)
	joint("Neck", torso, head, CFrame.new(0, 1, 0) * flip, CFrame.new(0, -0.5, 0) * flip)
	joint("Right Shoulder", torso, part("Right Arm", limb, yellow), CFrame.new(1, 0.5, 0) * right, CFrame.new(-0.5, 0.5, 0) * right)
	joint("Left Shoulder", torso, part("Left Arm", limb, yellow), CFrame.new(-1, 0.5, 0) * left, CFrame.new(0.5, 0.5, 0) * left)
	joint("Right Hip", torso, part("Right Leg", limb, gray), CFrame.new(1, -1, 0) * right, CFrame.new(0.5, 1, 0) * right)
	joint("Left Hip", torso, part("Left Leg", limb, gray), CFrame.new(-1, -1, 0) * left, CFrame.new(-0.5, 1, 0) * left)

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = model
	Instance.new("Animator").Parent = humanoid

	model.PrimaryPart = root
	return { model = model, root = root, height = 3, colors = colors }
end

local function cloneHero(character: Model): (Actor, number)
	local wasArchivable = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = wasArchivable
	model.Name = "Hero"

	for _, item in model:GetDescendants() do
		if
			item:IsA("LuaSourceContainer")
			or item:IsA("Tool")
			or item:IsA("ForceField")
			or item:IsA("Sound")
			or item:IsA("BillboardGui")
			or item:IsA("BodyMover")
		then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			-- First-person players have their own body hidden; the copy must show.
			item.LocalTransparencyModifier = 0
		end
	end

	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = model:FindFirstChild("Head") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root.Anchored = true
	model.PrimaryPart = root
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

	-- Height of the root part above the floor when standing.
	local height = root.Size.Y / 2 + humanoid.HipHeight
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = model:FindFirstChild("Left Leg") :: BasePart?
		height += if leg then leg.Size.Y else 2
	end
	local headY = height + root.Size.Y / 2 + head.Size.Y / 2
	return { model = model, root = root, height = height, colors = {} }, headY
end

function Stage.origin(): CFrame
	return CFrame.new(Config.SetOrigin)
end

-- Where dummy `index` stands at the start, in set space, facing the hero.
function Stage.dummyHome(index: number): CFrame
	local middle = (Config.Dummies.Count + 1) / 2
	local angle = math.rad((index - middle) * Config.Dummies.SpacingDegrees)
	local position = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * Config.Dummies.Distance
	return CFrame.lookAt(position, Vector3.zero)
end

-- Moves an actor so its feet are at `feet` (set space).
function Stage.place(actor: Actor, feet: CFrame)
	actor.model:PivotTo(Stage.origin() * feet * CFrame.new(0, actor.height, 0))
end

function Stage.show(instance: Instance, visible: boolean)
	local parent = if visible then folder else nil
	if instance.Parent ~= parent then
		instance.Parent = parent
	end
end

function Stage.open()
	local character = Players.LocalPlayer.Character :: Model
	local hero, headY = cloneHero(character)

	-- The folder and dummies are built once and reused on later activations.
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "OverrideSet"
		folder = created
		for index = 1, Config.Dummies.Count do
			dummies[index] = makeDummy(index)
		end
	end
	local set = folder :: Folder
	set.Parent = Workspace

	Stage.place(hero, CFrame.identity)
	hero.model.Parent = set
	for index, dummy in dummies do
		Stage.place(dummy, Stage.dummyHome(index))
		dummy.model.Parent = set
	end

	return {
		folder = set,
		hero = hero,
		headY = headY,
		dummies = dummies,
		close = function()
			hero.model:Destroy()
			set.Parent = nil
		end,
	}
end

return Stage
]==])
made.Overlay = make("ModuleScript", "Overlay", package, [==[
--!strict
-- Full-screen layer: black, single flashes, and the testing readout.

local Players = game:GetService("Players")

local Config = require(script.Parent.Config)
local Ease = require(script.Parent.Ease)

local Overlay = {}

local gui: ScreenGui? = nil
local black: Frame
local topBar: Frame
local bottomBar: Frame
local flash: Frame
local readout: TextLabel

local function fill(name: string, color: Color3, zIndex: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	return frame
end

function Overlay.open(): ScreenGui
	if not gui then
		local created = Instance.new("ScreenGui")
		created.Name = "OverrideOverlay"
		created.ResetOnSpawn = false
		created.DisplayOrder = 1000
		created.ScreenInsets = Enum.ScreenInsets.None -- cover notches and the top bar area

		flash = fill("Flash", Color3.new(1, 1, 1), 1)
		flash.Parent = created
		black = fill("Black", Color3.new(0, 0, 0), 2)
		black.Parent = created
		topBar = fill("TopBar", Color3.new(0, 0, 0), 2)
		topBar.Parent = created
		bottomBar = fill("BottomBar", Color3.new(0, 0, 0), 2)
		bottomBar.AnchorPoint = Vector2.new(0, 1)
		bottomBar.Position = UDim2.fromScale(0, 1)
		bottomBar.Parent = created

		readout = Instance.new("TextLabel")
		readout.Name = "Readout"
		readout.Position = UDim2.fromOffset(16, 64)
		readout.Size = UDim2.fromOffset(330, 28)
		readout.BackgroundColor3 = Color3.new(0, 0, 0)
		readout.BackgroundTransparency = 0.3
		readout.TextColor3 = Color3.fromRGB(0, 255, 110)
		readout.Font = Enum.Font.Code
		readout.TextSize = 18
		readout.ZIndex = 3
		readout.Parent = created
		gui = created
	end
	local screen = gui :: ScreenGui
	readout.Visible = Config.Debug.ShowReadout
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screen
end

function Overlay.update(t: number, shotName: string)
	-- Hard cut to black, then a quick reveal.
	black.BackgroundTransparency = Ease.span(t, 0.1, 0.3)

	-- TV shutoff: black closes in from top and bottom. Pass 5 adds the green line and glitches.
	local closed = Ease.outCubic(Ease.span(t, Config.Beats.Shutoff, Config.Duration - 0.05))
	topBar.Size = UDim2.fromScale(1, closed / 2)
	bottomBar.Size = UDim2.fromScale(1, closed / 2)

	local strength = 0
	for _, item in Config.Flashes do
		local age = t - item.Time
		if age >= 0 and age < item.Fade then
			strength = item.Peak * (1 - age / item.Fade)
			flash.BackgroundColor3 = item.Color
		end
	end
	flash.BackgroundTransparency = 1 - strength

	if readout.Visible then
		readout.Text = string.format("%05.2f  %s", t, shotName)
	end
end

function Overlay.close()
	if gui then
		gui.Parent = nil
	end
end

return Overlay
]==])
made.Director = make("ModuleScript", "Director", package, [==[
--!strict
-- Runs the scene. One clock (os.clock since the start) drives everything, and
-- one cleanup path puts everything back, however the scene ends.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)
local Overlay = require(script.Parent.Overlay)
local Shots = require(script.Parent.Shots)
local Snapshot = require(script.Parent.Snapshot)
local Stage = require(script.Parent.Stage)

-- Each track has open(ctx), update(ctx, t) and close(). Those with prepare(low)
-- build their parts once, when you join, and reuse them every time.
local tracks: { any } = {
	require(script.Parent.Tracks.World),
	require(script.Parent.Tracks.CodeRain),
	require(script.Parent.Tracks.Blocking),
}

local STEP_NAME = "OverrideScene"
local HERO_WALK = -7 -- how far the hero walks toward the camera in ARMY

local Director = {}

local stopCurrent: ((reason: string) -> ())? = nil

local function lockControls(): () -> ()
	local scripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if not module then
		return function() end -- custom controls: the server's anchor still holds you
	end
	local ok, controls = pcall(function()
		return (require(module) :: any):GetControls()
	end)
	if not ok or not controls or controls.controlsEnabled == false then
		return function() end
	end
	controls:Disable()
	return function()
		controls:Enable()
	end
end

local function hideCoreGui(): () -> ()
	local hidden = {}
	for _, item in Enum.CoreGuiType:GetEnumItems() do
		if item ~= Enum.CoreGuiType.All then
			pcall(function()
				if StarterGui:GetCoreGuiEnabled(item) then
					StarterGui:SetCoreGuiEnabled(item, false)
					table.insert(hidden, item)
				end
			end)
		end
	end
	return function()
		for _, item in hidden do
			pcall(function()
				StarterGui:SetCoreGuiEnabled(item, true)
			end)
		end
	end
end

local function setLighting(snapshot: any)
	-- Night with no sun: only the ambient color and the set's own lights remain.
	local black = Color3.new(0, 0, 0)
	local values = {
		ClockTime = 0,
		Brightness = 0,
		ExposureCompensation = 0,
		Ambient = Config.Look.Ambient,
		OutdoorAmbient = Config.Look.Ambient,
		ColorShift_Top = black,
		ColorShift_Bottom = black,
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		GlobalShadows = false,
		FogColor = black,
		FogStart = 60,
		FogEnd = 190,
	}
	for property, value in values :: { [string]: any } do
		snapshot:set(Lighting, property, value)
	end
	for _, container in { Lighting, Workspace.CurrentCamera } :: { Instance } do
		for _, effect in container:GetChildren() do
			if effect:IsA("PostEffect") then
				snapshot:set(effect, "Enabled", false)
			elseif effect:IsA("Atmosphere") then
				snapshot:set(effect, "Density", 0)
				snapshot:set(effect, "Haze", 0)
				snapshot:set(effect, "Glare", 0)
			end
		end
	end
	local clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		snapshot:set(clouds, "Enabled", false)
	end
end

local function lowQuality(): boolean
	if Config.Quality == "Auto" then
		return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end
	return Config.Quality == "Low"
end

-- Builds the set ahead of time, so pressing V does not cause a hitch.
function Director.prepare()
	for _, track in tracks do
		if track.prepare then
			track.prepare(lowQuality())
		end
	end
end

function Director.isPlaying(): boolean
	return stopCurrent ~= nil
end

function Director.stop(reason: string)
	if stopCurrent then
		stopCurrent(reason)
	end
end

-- Returns false if there is no living character. onEnded always fires exactly once
-- after a true return, and only when everything has been restored.
function Director.play(onEnded: (reason: string) -> ()): boolean
	if stopCurrent then
		return false
	end
	local player = Players.LocalPlayer
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not character
		or not humanoid
		or humanoid.Health <= 0
		or not character:FindFirstChild("HumanoidRootPart")
		or not character:FindFirstChild("Head")
	then
		return false
	end

	local undo: { () -> () } = {}
	local ended = false

	local function finish(reason: string)
		if ended then
			return
		end
		ended = true
		-- Last thing changed is the first thing restored. One failure never blocks the rest.
		for index = #undo, 1, -1 do
			local ok, message = pcall(undo[index])
			if not ok then
				warn("[Override] cleanup problem:", message)
			end
		end
		stopCurrent = nil
		onEnded(reason)
	end
	stopCurrent = finish

	local function setup()
		local function listen(signal: RBXScriptSignal, callback: (...any) -> ())
			local connection = signal:Connect(callback)
			table.insert(undo, function()
				connection:Disconnect()
			end)
		end
		listen(humanoid.Died, function()
			finish("died")
		end)
		listen(player.CharacterRemoving, function()
			finish("character removed")
		end)

		table.insert(undo, lockControls())

		local snapshot = Snapshot.new()
		table.insert(undo, function()
			snapshot:restore()
		end)

		-- Camera
		local camera = Workspace.CurrentCamera
		local savedView = camera.CFrame
		table.insert(undo, function()
			camera.CFrame = savedView -- so you end up looking the same way as before
		end)
		snapshot:set(camera, "CameraType", Enum.CameraType.Scriptable)
		setLighting(snapshot)

		-- UI, including any that appears mid-scene
		local overlay = Overlay.open()
		table.insert(undo, Overlay.close)
		local playerGui = overlay.Parent :: Instance
		local function hide(item: Instance)
			if item:IsA("LayerCollector") and item ~= overlay then
				snapshot:set(item, "Enabled", false)
			end
		end
		for _, item in playerGui:GetChildren() do
			hide(item)
		end
		listen(playerGui.ChildAdded, hide)
		table.insert(undo, hideCoreGui())
		snapshot:set(UserInputService, "MouseIconEnabled", false)

		-- Set and actors
		local ctx: any = Stage.open()
		table.insert(undo, ctx.close)
		ctx.heroWalk = HERO_WALK
		ctx.low = lowQuality()
		for _, track in tracks do
			table.insert(undo, track.close)
			track.open(ctx)
		end
		local shots = Shots.build(ctx.headY, HERO_WALK)
		local origin = Stage.origin()

		-- The master clock
		local startedAt = os.clock()
		local function step()
			local t = Config.Debug.StartAt + (os.clock() - startedAt) * Config.Debug.TimeScale
			if t >= Config.Duration then
				finish("completed")
				return
			end
			local ok, message = xpcall(function()
				snapshot:hold()
				for _, track in tracks do
					track.update(ctx, t)
				end
				local shot = Shots.find(shots, t)
				local view, fov = Shots.sample(shot, t)
				camera.CFrame = origin * view * Shots.shake(t)
				snapshot:set(camera, "FieldOfView", fov)
				Overlay.update(t, shot.name)
			end, debug.traceback)
			if not ok then
				warn("[Override] stopped by an error:", message)
				finish("error")
			end
		end
		step() -- first frame now, so there is no flash of the wrong view
		if not ended then
			RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Camera.Value + 1, step)
			table.insert(undo, function()
				RunService:UnbindFromRenderStep(STEP_NAME)
			end)
		end
	end

	local ok, message = xpcall(setup, debug.traceback)
	if not ok then
		warn("[Override] could not start:", message)
		finish("error")
	end
	return true
end

return Director
]==])
made.World = make("ModuleScript", "World", tracks, [==[
--!strict
-- The black room, the circuit-board floor, the lights, and the bloom.

local Lighting = game:GetService("Lighting")

local Config = require(script.Parent.Parent.Config)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local World = {}

local ROOM = 300
local ROOM_HEIGHT = 170
local FLOOR_REACH = 62 -- circuit lines stop here

type Built = { folder: Folder, heroLights: Part, effects: { Instance } }
local built: Built? = nil

local function light(parent: Instance, offset: Vector3, color: Color3, brightness: number, range: number)
	local attachment = Instance.new("Attachment")
	attachment.Position = offset
	attachment.Parent = parent
	local point = Instance.new("PointLight")
	point.Color = color
	point.Brightness = brightness
	point.Range = range
	point.Shadows = false
	point.Parent = attachment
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
	light(heroLights, Vector3.new(4, 3, -6), look.KeyLight, look.KeyBrightness, 20)
	light(heroLights, Vector3.new(-3, 4, 5), look.RimLight, look.RimBrightness, 16)
	heroLights.Parent = folder

	-- One light over the dummies.
	local rigLight = Make.part("RigLight", Vector3.one, black)
	rigLight.Transparency = 1
	rigLight.CFrame = origin * CFrame.new(0, 9, -13)
	light(rigLight, Vector3.zero, look.DummyLight, look.DummyBrightness, 36)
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

	return { folder = folder, heroLights = heroLights, effects = { bloom, grade } }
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

function World.update(ctx: any, _t: number)
	local set = built :: Built
	set.heroLights.CFrame = ctx.hero.root.CFrame
end

function World.close()
	if built then
		for _, effect in built.effects do
			effect.Parent = nil
		end
	end
end

return World
]==])
made.CodeRain = make("ModuleScript", "CodeRain", tracks, [==[
--!strict
-- Columns of falling characters on every side.
-- Each panel is an invisible part with text on it. The text stays still on the
-- panel and the panel falls, which is far cheaper than redrawing text every frame.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local CodeRain = {}

local PIXELS = 16 -- per stud
local PANEL_HEIGHT = 32
local TOP = 104 -- panels start with their middle here...
local CYCLE = 120 -- ...and fall this far before starting again, below the floor
local CENTER_Z = -10 -- the camera works in front of and behind the hero, so center on that

local GLYPHS = string.split("0123456789ABCDEFXZ0101$#%*+-=/?!:;[]{}|^~", "")
table.insert(GLYPHS, "&lt;")
table.insert(GLYPHS, "&gt;")
table.insert(GLYPHS, "&amp;")

type Faller = { rotation: CFrame, x: number, z: number, speed: number, offset: number }
type Column = { label: TextLabel, rows: number, glow: number }

local random = Random.new(29)
local folder: Folder? = nil
local parts: { BasePart } = {}
local fallers: { Faller } = {}
local frames: { CFrame } = {}
local columns: { Column } = {}
local lastSwap = -1

-- One character per line, dim at the top, brightening to a white-hot head.
local function write(rows: number, glow: number): string
	local lines = table.create(rows)
	for row = 1, rows do
		local a = (row / rows) ^ 1.5 * glow
		local r, g, b = 0, 20 + 235 * a, 8 + 102 * a
		if row == rows then
			r, g, b = 200 * glow, 255 * glow, 220 * glow
		elseif random:NextNumber() < 0.12 then
			g, b = g * 0.45, b * 0.45
		end
		lines[row] = string.format('<font color="rgb(%d,%d,%d)">%s</font>', r, g, b, GLYPHS[random:NextInteger(1, #GLYPHS)])
	end
	return table.concat(lines, "\n")
end

local function addFaller(part: BasePart, angle: number, radius: number, speed: number, offset: number)
	local x, z = math.sin(angle) * radius, CENTER_Z + math.cos(angle) * radius
	table.insert(parts, part)
	table.insert(fallers, {
		-- The part's front face, which carries the text, looks at the middle.
		rotation = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(0, 0, CENTER_Z)).Rotation,
		x = x,
		z = z,
		speed = speed,
		offset = offset,
	})
end

local function addPanel(parent: Instance, angle: number, radius: number, width: number, count: number, glow: number, speed: number, offset: number)
	local part = Make.part("Rain", Vector3.new(width, PANEL_HEIGHT, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0
	gui.Brightness = Config.Look.RainBrightness
	gui.Parent = part

	local slot = width * PIXELS / count
	for index = 1, count do
		local size = random:NextInteger(15, math.floor(math.min(slot, 32)))
		local most = math.floor(PANEL_HEIGHT * PIXELS / (size * 1.2))
		local rows = random:NextInteger(math.floor(most * 0.4), most)
		local columnGlow = glow * random:NextNumber(0.35, 1)

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset((index - 1) * slot, random:NextNumber() * (most - rows) * size * 1.2)
		label.Size = UDim2.fromOffset(slot, rows * size * 1.2)
		label.Font = Enum.Font.Code
		label.TextSize = size
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.TextColor3 = Color3.new(1, 1, 1) -- each character carries its own color
		label.RichText = true
		label.Text = write(rows, columnGlow)
		label.Parent = gui
		table.insert(columns, { label = label, rows = rows, glow = columnGlow })
	end
	part.Parent = parent
	addFaller(part, angle, radius, speed, offset)
end

function CodeRain.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "CodeRain"
	folder = created

	local rings = if low
		then { { lanes = 26, radius = 47, width = 8, columns = 3, glow = 1, copies = 3 }, { lanes = 16, radius = 72, width = 15, columns = 5, glow = 0.55, copies = 2 } }
		else { { lanes = 36, radius = 47, width = 7.5, columns = 4, glow = 1, copies = 3 }, { lanes = 28, radius = 72, width = 13, columns = 6, glow = 0.55, copies = 2 } }
	for _, ring in rings do
		for lane = 1, ring.lanes do
			local angle = (lane + random:NextNumber(-0.2, 0.2)) / ring.lanes * math.pi * 2
			local radius = ring.radius + random:NextNumber(0, 14)
			local speed = random:NextNumber(Config.Look.RainSlowest, Config.Look.RainFastest)
			local offset = random:NextNumber(0, CYCLE)
			for copy = 0, ring.copies - 1 do
				addPanel(created, angle, radius, ring.width, ring.columns, ring.glow, speed, offset + copy * CYCLE / ring.copies)
			end
		end
	end

	-- Small drifting dashes, and thin fixed lines running floor to ceiling.
	for _ = 1, if low then 24 else 60 do
		local dash = Make.part("Dash", Vector3.new(random:NextNumber(0.3, 1.1), 0.16, 0.05), Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.3, 0.8)), Enum.Material.Neon)
		dash.Parent = created
		addFaller(dash, random:NextNumber(0, math.pi * 2), random:NextNumber(41, 58), random:NextNumber(1, 5), random:NextNumber(0, CYCLE))
	end
	for index = 1, 16 do
		local angle = (index + random:NextNumber(-0.3, 0.3)) / 16 * math.pi * 2
		local radius = random:NextNumber(45, 65)
		local line = Make.part("Wire", Vector3.new(0.07, 110, 0.07), Config.Look.FloorLine:Lerp(Color3.new(0, 0, 0), 0.55), Enum.Material.Neon)
		line.CFrame = Stage.origin() * CFrame.new(math.sin(angle) * radius, 55, CENTER_Z + math.cos(angle) * radius)
		line.Parent = created
	end
end

function CodeRain.open(ctx: any)
	CodeRain.prepare(ctx.low)
	lastSwap = -1;
	(folder :: Folder).Parent = ctx.folder
end

function CodeRain.update(ctx: any, t: number)
	local base = Config.SetOrigin
	for index, faller in fallers do
		local y = TOP - (faller.offset + faller.speed * t) % CYCLE
		frames[index] = CFrame.new(base.X + faller.x, base.Y + y, base.Z + faller.z) * faller.rotation
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	-- A few columns change their characters each moment, so the code feels alive.
	local tick = math.floor(t * 12)
	if tick ~= lastSwap and not ctx.low then
		lastSwap = tick
		for _ = 1, 3 do
			local column = columns[random:NextInteger(1, #columns)]
			column.label.Text = write(column.rows, column.glow)
		end
	end
end

function CodeRain.close() end

return CodeRain
]==])
made.Blocking = make("ModuleScript", "Blocking", tracks, [==[
--!strict
-- STAND-INS. Gray blocks that show where and when things happen.
-- Later passes replace these one at a time with the real effects.
-- Everything is worked out from the clock, so any moment can be jumped to.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Blocking = {}

local beats = Config.Beats
local ARMY_SPACING = 4
local ARMY_Z = 2
local HACKED = Color3.fromRGB(35, 35, 35)

local props: { [string]: any }? = nil

local function block(name: string, size: Vector3, shade: number): Part
	return Make.part(name, size, Color3.fromRGB(shade, shade, shade))
end

local function build(): { [string]: any }
	local built: { [string]: any } = {
		keyboard = block("Keyboard", Vector3.new(3, 0.15, 1.2), 190),
		screen = block("MainScreen", Vector3.new(6, 2.7, 0.1), 210),
		leftPanel = block("LeftPanel", Vector3.new(3.6, 2, 0.1), 170),
		rightPanel = block("RightPanel", Vector3.new(2.4, 2, 0.1), 170),
		skull = block("Skull", Vector3.new(22, 30, 10), 200),
		leftEye = block("LeftEye", Vector3.new(5, 5, 1), 30),
		rightEye = block("RightEye", Vector3.new(5, 5, 1), 30),
		blast = block("Blast", Vector3.one, 235),
		traces = {},
	}
	built.blast.Shape = Enum.PartType.Ball
	built.blast.Transparency = 0.35
	for index = 1, Config.Dummies.Count do
		built.traces[index] = block("Trace", Vector3.one, 240)
	end
	return built
end

function Blocking.open(ctx: any)
	local p = props
	if not p then
		p = build()
		props = p
	end
	assert(p)
	local origin = Stage.origin()
	local s = ctx.headY / 4.5
	p.keyboard.CFrame = origin * CFrame.new(0, 2.6 * s, -1.9 * s) * CFrame.Angles(math.rad(12), 0, 0)
	p.screen.CFrame = origin * CFrame.new(-3.5 * s, 3.8 * s, -5.6 * s) * CFrame.Angles(0, math.rad(-8), 0)
	p.leftPanel.CFrame = origin * CFrame.new(-10.3 * s, 3.1 * s, -6.6 * s) * CFrame.Angles(0, math.rad(35), 0)
	p.rightPanel.CFrame = origin * CFrame.new(2 * s, 2.2 * s, -4 * s) * CFrame.Angles(0, math.rad(-25), 0) * CFrame.Angles(math.rad(-30), 0, 0)
end

local function updateDummy(ctx: any, index: number, t: number)
	local dummy = ctx.dummies[index]
	local shown = true
	local feet = Stage.dummyHome(index)

	if t >= beats.Army then
		-- They fill in from the right of the picture to the left.
		shown = t >= Config.ArmyFirst + (index - 1) * Config.ArmyStep
		feet = CFrame.new((index - (Config.Dummies.Count + 1) / 2) * ARMY_SPACING, 0, ARMY_Z)
	elseif t >= beats.SkullForms then
		shown = false
	elseif t >= beats.Pull then
		local lift = Ease.outCubic(Ease.span(t, beats.Pull, beats.Collapse)) * 6
		local lifted = feet.Position + Vector3.new(0, lift, 0)
		-- Rush upward first, then spiral in to the point where the skull will form.
		local collapse = Ease.span(t, beats.Collapse, beats.SkullForms)
		local gather = collapse ^ 3
		local angle = gather * math.pi * 1.5 + index * math.pi * 2 / Config.Dummies.Count
		local swirl = Vector3.new(math.cos(angle), math.sin(angle), 0) * math.sin(gather * math.pi) * 4
		local target = Config.Skull.Center - Vector3.new(0, 3, 0)
		local across = Ease.mix(lifted, target, gather)
		local height = Ease.mix(lifted.Y, target.Y, Ease.outCubic(collapse))
		local position = Vector3.new(across.X, height, across.Z) + swirl
		feet = CFrame.new(position) * feet.Rotation * CFrame.Angles(0, 0, gather * 6)
	end

	Stage.show(dummy.model, shown)
	if shown then
		Stage.place(dummy, feet)
	end

	local hacked = t >= beats.Takeover + (index - 1) * Config.TakeoverStep
	if dummy.hacked ~= hacked then
		dummy.hacked = hacked
		for part, color in dummy.colors do
			part.Color = if hacked then HACKED else color
		end
	end
end

function Blocking.update(ctx: any, t: number)
	local p = props
	if not p then
		return
	end
	local origin = Stage.origin()

	-- Typing station
	local hacking = t < beats.Dive
	Stage.show(p.keyboard, hacking)
	Stage.show(p.screen, hacking)
	Stage.show(p.leftPanel, hacking)
	Stage.show(p.rightPanel, hacking)

	-- Floor lines racing out to the dummies
	local reach = Ease.span(t, beats.Dive + 0.2, beats.Takeover)
	for index, trace in p.traces do
		local shown = reach > 0 and t < beats.Charge
		Stage.show(trace, shown)
		if shown then
			local target = Stage.dummyHome(index).Position
			local length = math.max(target.Magnitude * reach, 0.1)
			trace.Size = Vector3.new(0.3, 0.1, length)
			trace.CFrame = origin * CFrame.lookAt(target.Unit * length / 2 + Vector3.new(0, 0.05, 0), target + Vector3.new(0, 0.05, 0))
		end
	end

	for index in ctx.dummies do
		updateDummy(ctx, index, t)
	end

	-- Skull: grows downward from its top, then swells just before the cut
	local skullShown = t >= beats.SkullForms and t < beats.Explosion
	Stage.show(p.skull, skullShown)
	if skullShown then
		local swell = 1 + 0.12 * Ease.inOut(Ease.span(t, beats.SkullSwell, beats.Snap))
		local height = Config.Skull.Height * swell
		local formed = math.max(Ease.span(t, beats.SkullForms, beats.SkullAwakens - 0.05), 0.02)
		local top = Config.Skull.Center.Y + height / 2
		p.skull.Size = Vector3.new(22 * swell, height * formed, 10 * swell)
		p.skull.CFrame = origin * CFrame.new(Config.Skull.Center.X, top - height * formed / 2, Config.Skull.Center.Z)
		for side, eye in { [-1] = p.leftEye, [1] = p.rightEye } do
			eye.CFrame = origin * CFrame.new(Config.Skull.Center + Vector3.new(side * 5 * swell, 2, 5 * swell + 0.2))
		end
	end
	local eyesOpen = skullShown and t >= beats.SkullAwakens
	Stage.show(p.leftEye, eyesOpen)
	Stage.show(p.rightEye, eyesOpen)

	-- Explosion
	local exploding = t >= beats.Explosion and t < beats.Army
	Stage.show(p.blast, exploding)
	if exploding then
		local size = 10 + 58 * Ease.outCubic(Ease.span(t, beats.Explosion, beats.Explosion + 0.4))
		p.blast.Size = Vector3.one * size
		p.blast.CFrame = origin * CFrame.new(Config.Skull.Center)
	end

	-- Hero walks toward the camera during ARMY
	local walk = ctx.heroWalk * Ease.span(t, beats.Army, beats.Pose)
	Stage.place(ctx.hero, CFrame.new(0, 0, walk))
end

function Blocking.close() end

return Blocking
]==])
made.OverrideServer = make("Script", "OverrideServer", nil, [==[
--!strict
-- Decides who may activate, holds them still, and always lets them go again.
-- It creates no visuals.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any

local GRACE = 3 -- extra seconds before the server releases a player whose client went quiet

local activate = Instance.new("RemoteFunction")
activate.Name = "Activate"
local finished = Instance.new("RemoteEvent")
finished.Name = "Finished"

local readyAt: { [Player]: number } = {}
local releases: { [Player]: () -> () } = {}

local function release(player: Player)
	local undo = releases[player]
	if undo then
		releases[player] = nil
		undo()
	end
end

local function hold(player: Player, humanoid: Humanoid, root: BasePart)
	local wasAnchored = root.Anchored
	root.Anchored = true

	local died = humanoid.Died:Connect(function()
		release(player)
	end)
	local function undo()
		died:Disconnect()
		if root.Parent then
			root.Anchored = wasAnchored
			if not wasAnchored then
				pcall(function()
					root:SetNetworkOwner(player)
				end)
			end
		end
	end
	releases[player] = undo

	task.delay(Config.Duration / Config.Debug.TimeScale + GRACE, function()
		if releases[player] == undo then
			release(player)
		end
	end)
end

-- Returns: allowed, seconds until the next activation is possible.
activate.OnServerInvoke = function(player: Player): (boolean, number)
	local now = os.clock()
	local remaining = (readyAt[player] or 0) - now
	if remaining > 0 then
		return false, remaining
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if releases[player] or not humanoid or not root or not root:IsA("BasePart") then
		return false, 0
	end
	-- Holding a seated player would freeze the whole vehicle.
	if humanoid.Health <= 0 or humanoid.SeatPart then
		return false, 0
	end

	readyAt[player] = now + Config.Cooldown
	hold(player, humanoid, root)
	return true, Config.Cooldown
end

finished.OnServerEvent:Connect(release)

Players.PlayerAdded:Connect(function(player)
	player.CharacterRemoving:Connect(function()
		release(player)
	end)
end)
for _, player in Players:GetPlayers() do
	player.CharacterRemoving:Connect(function()
		release(player)
	end)
end
Players.PlayerRemoving:Connect(function(player)
	release(player)
	readyAt[player] = nil
end)

activate.Parent = package
finished.Parent = package
]==])
made.OverrideClient = make("LocalScript", "OverrideClient", nil, [==[
--!strict
-- The pill, the V key, and asking the server for permission.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any
local Director = require(package:WaitForChild("Director")) :: any
local activate = package:WaitForChild("Activate") :: RemoteFunction
local finished = package:WaitForChild("Finished") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "OverridePill"
gui.ResetOnSpawn = false

local pill = Instance.new("TextButton")
pill.Name = "Pill"
pill.AnchorPoint = Vector2.new(0.5, 1)
pill.Position = UDim2.new(0.5, 0, 1, -Config.PillBottomOffset)
pill.Size = UDim2.fromOffset(140, 34)
pill.BackgroundColor3 = Color3.fromRGB(6, 12, 9)
pill.BackgroundTransparency = 0.15
pill.Text = Config.PillText
pill.TextColor3 = Color3.fromRGB(0, 255, 110)
pill.Font = Enum.Font.Code
pill.TextSize = 16
pill.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = pill
local stroke = Instance.new("UIStroke")
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Color = Color3.fromRGB(0, 255, 110)
stroke.Parent = pill
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function setReady(ready: boolean)
	pill.TextTransparency = if ready then 0 else 0.6
	stroke.Transparency = if ready then 0.3 else 0.8
end
setReady(true)
Director.prepare()

local waiting = false
local cooldownToken = 0

local function startCooldown(seconds: number)
	cooldownToken += 1
	local token = cooldownToken
	setReady(false)
	task.delay(seconds, function()
		if token == cooldownToken then
			setReady(true)
		end
	end)
end

local function tryActivate()
	if waiting or Director.isPlaying() then
		return
	end
	waiting = true
	local ok, allowed, seconds = pcall(function()
		return activate:InvokeServer()
	end)
	waiting = false
	if not ok then
		return
	end
	if seconds > 0 then
		startCooldown(seconds)
	end
	if not allowed then
		return
	end
	local started = Director.play(function()
		finished:FireServer()
	end)
	if not started then
		finished:FireServer() -- died while asking: let the server unlock us
	end
end

UserInputService.InputBegan:Connect(function(input, handled)
	if not handled and input.KeyCode == Config.ActivateKey then
		tryActivate()
	end
end)
pill.Activated:Connect(tryActivate) -- touch screens have no V key
]==])
put(package, game:GetService("ReplicatedStorage"))
put(made.OverrideServer, game:GetService("ServerScriptService"))
put(made.OverrideClient, game:GetService("StarterPlayer").StarterPlayerScripts)
print("OVERRIDE pass 2 installed. Press Play, then V.")
