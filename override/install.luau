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
	Hot = Color3.fromRGB(210, 255, 228), -- white-green cores
	HackedBody = Color3.fromRGB(4, 10, 7),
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
	EyesAt = 8.5,
	Glitches = { 9.0, 9.65 }, -- the slices jump sideways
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
Config.TraceLaunch = 2.75 -- the energy lines leave your feet
Config.TakeoverStep = 0.16 -- delay between one dummy being hit and the next
Config.ArmyFirst = 11.9 -- first dummy appears behind you
Config.ArmyStep = 0.28

-- What gets typed on the main screen, and when
Config.Typing = {
	First = "LINK",
	FirstAt = 0.72,
	FirstStep = 0.12,
	LinkedAt = 1.42, -- "OK 05/05 LINKED" appears
	Second = "OVERRIDE",
	SecondAt = 1.7,
	SecondStep = 0.085,
	EnterAt = 2.42,
	BoundAt = 1.15, -- the 5 rigs are listed as BOUND
	BoundStep = 0.09,
}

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

-- Blocks of picture tearing across the screen. Amount 1 shows about 24 small blocks.
Config.ScreenGlitches = {
	{ From = 6.6, To = 7.0, Amount = 1 },
	{ From = 7.0, To = 7.6, Amount = 0.35 },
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
made.Draw = make("ModuleScript", "Draw", package, [==[
--!strict
-- Small helpers for drawing glowing lines and text on SurfaceGuis and BillboardGuis.
-- Positions are in the canvas units passed in, and stored as fractions of the canvas,
-- so the same drawing works at any size.

local Draw = {}

export type Canvas = { parent: GuiBase2d, width: number, height: number }

function Draw.box(canvas: Canvas, x: number, y: number, w: number, h: number, color: Color3, transparency: number?): Frame
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromScale(x / canvas.width, y / canvas.height)
	frame.Size = UDim2.fromScale(w / canvas.width, h / canvas.height)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = transparency or 0
	frame.BorderSizePixel = 0
	frame.Parent = canvas.parent
	return frame
end

function Draw.line(canvas: Canvas, x1: number, y1: number, x2: number, y2: number, thickness: number, color: Color3): Frame
	local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local frame = Draw.box(canvas, (x1 + x2) / 2, (y1 + y2) / 2, length + thickness * 0.5, thickness, color)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Rotation = math.deg(math.atan2(y2 - y1, x2 - x1))
	return frame
end

-- Joins the points {x, y, x, y, ...} with lines.
function Draw.outline(canvas: Canvas, points: { number }, thickness: number, color: Color3)
	for i = 1, #points - 3, 2 do
		Draw.line(canvas, points[i], points[i + 1], points[i + 2], points[i + 3], thickness, color)
	end
end

function Draw.text(canvas: Canvas, x: number, y: number, text: string, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(x / canvas.width, y / canvas.height)
	label.Size = UDim2.fromScale(1 - x / canvas.width, size * 1.2 / canvas.height)
	label.Font = Enum.Font.Code
	label.TextSize = size
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Text = text
	label.Parent = canvas.parent
	return label
end

return Draw
]==])
made.Flare = make("ModuleScript", "Flare", package, [==[
--!strict
-- A bright point with a wide horizontal streak, like light hitting a film lens.
-- With star = true it is a four-pointed star instead.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Flare = {}
Flare.__index = Flare

local function streak(parent: Instance, height: number, width: number, color: Color3, angle: number?): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(width, height)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Rotation = angle or 0
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 0.75),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.65, 0.75),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = frame
	frame.Parent = parent
	return frame
end

function Flare.new(parent: Instance, star: boolean?)
	local part = Make.part("Flare", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = part
	if star then
		for _, angle in { 45, -45 } do
			streak(gui, 0.13, 0.95, Config.Look.Green, angle)
			streak(gui, 0.07, 0.75, Config.Look.Hot, angle)
			streak(gui, 0.16, 0.3, Config.Look.Hot, angle)
		end
		streak(gui, 0.02, 1, Config.Look.Hot)
	else
		streak(gui, 0.35, 1, Config.Look.Green)
		streak(gui, 0.12, 0.8, Config.Look.Hot)
		local middle = streak(gui, 0.8, 0.14, Config.Look.Hot)
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = middle
	end
	part.Parent = parent
	return setmetatable({ part = part, gui = gui }, Flare)
end

-- width and height are in studs. A width of 0 hides it.
function Flare.set(self: any, position: Vector3, width: number, height: number)
	local shown = width > 0.05
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if shown then
		self.part.CFrame = CFrame.new(position)
		self.gui.Size = UDim2.fromScale(width, height)
	end
end

function Flare.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Flare
]==])
made.Glitch = make("ModuleScript", "Glitch", package, [==[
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

function Glitch.new(parent: Instance, count: number, longest: number)
	local parts: { BasePart } = {}
	local parked: { CFrame } = {}
	local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0)) -- under the floor
	local black = Color3.new(0, 0, 0)
	for index = 1, count do
		local length = random:NextNumber(0.15, 1) ^ 1.6 * longest
		local color = Config.Look.Green:Lerp(black, random:NextNumber(0, 0.75))
		if index % 6 == 0 then
			color = Config.Look.Hot
		elseif index % 5 == 0 then
			color = black
		end
		parts[index] = Make.part("Slice", Vector3.new(length, random:NextNumber(0.04, 0.17), 0.06), color, Enum.Material.Neon)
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
					random:NextNumber(-0.5, 0.5) * size.X,
					random:NextNumber(-0.5, 0.5) * size.Y,
					random:NextNumber(-0.5, 0.5) * size.Z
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
]==])
made.Bolt = make("ModuleScript", "Bolt", package, [==[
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
				{ 1.7, 0.4, 5.2, -1.3, 40, -18, 50, 0 },
				{ 2.3, -2.7, 3.5, -2.4, 25, -1, 50, 0 },
				{ 2.5, -2.9, 3.4, -2.9, 22, 0, 50, 0 },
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
				{ 7.6, -0.3, 4.2, 6.9, 0, 14.5, 60, 0 },
			}),
		},
		{
			name = "SKULL FORMS",
			start = beats.SkullForms,
			flow = true,
			keys = scaled({
				{ 7.6, -0.3, 4.2, 6.9, 0, 14.5, 60, 0 },
				{ 7.8, -1.0, 4.1, 6.4, 0, 15, 60, 0 },
				{ 8.4, -1.7, 4.1, 6.2, 0, 14.5, 60, 0 },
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
local Draw = require(script.Parent.Draw)

local Stage = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
}

export type Dummy = Actor & {
	colors: { [BasePart]: Color3 }, -- original body colors
	limbs: { BasePart }, -- torso, arms and legs
	eyes: { BasePart }, -- glowing, hidden until hacked
	face: { BasePart }, -- plain face, hidden once hacked
	joints: { [string]: { motor: Motor6D, rest: CFrame } },
	emblem: SurfaceGui,
	outline: Highlight,
}

local folder: Folder? = nil
local dummies: { Dummy } = {}

-- Chest emblem, one character per pixel
local SKULL = {
	"..#######..",
	".#########.",
	"###########",
	"###########",
	"#...###...#",
	"#...###...#",
	"#...###...#",
	"#####.#####",
	".###...###.",
	"..#######..",
	"..#.#.#.#..",
	"..#.#.#.#..",
}

local function makeEmblem(torso: BasePart): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Emblem"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Enabled = false
	gui.Parent = torso
	local canvas = { parent = gui, width = 120, height = 120 }
	local hot, green = Config.Look.Hot, Config.Look.Green
	for row, text in SKULL do
		-- Merge neighboring pixels into one bar
		local from = 1
		while from <= #text do
			local first, last = string.find(text, "#+", from)
			if not first or not last then
				break
			end
			Draw.box(canvas, 38 + (first - 1) * 4, 34 + (row - 1) * 4, (last - first + 1) * 4, 4.2, hot)
			from = last + 1
		end
	end
	for _, side in { -1, 1 } do
		Draw.outline(canvas, { 60 + side * 28, 52, 60 + side * 40, 52, 60 + side * 50, 40, 60 + side * 50, 20 }, 1.6, green)
		Draw.outline(canvas, { 60 + side * 28, 66, 60 + side * 44, 66, 60 + side * 50, 74, 60 + side * 50, 98 }, 1.6, green)
	end
	return gui
end

local function makeDummy(index: number): Dummy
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

	local joints: { [string]: { motor: Motor6D, rest: CFrame } } = {}
	local function joint(name: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = a
		motor.Part1 = b
		motor.C0 = c0
		motor.C1 = c1
		motor.Parent = a
		joints[name] = { motor = motor, rest = c0 }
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

	local limbs: { BasePart } = {}
	for _, item in model:GetChildren() do
		if item:IsA("BasePart") and item ~= root then
			colors[item] = item.Color
			if item ~= head then
				table.insert(limbs, item)
			end
		end
	end

	-- Two faces on the front of the head: a plain one, and glowing slanted eyes.
	local function feature(name: string, size: Vector3, color: Color3, x: number, y: number, tilt: number, glowing: boolean): BasePart
		local p = part(name, size, color)
		if glowing then
			p.Material = Enum.Material.Neon
			p.Transparency = 1
			local oval = Instance.new("SpecialMesh")
			oval.MeshType = Enum.MeshType.Sphere
			oval.Parent = p
		end
		joint(name, head, p, CFrame.new(x, y, -0.58) * CFrame.Angles(0, -x * 0.7, math.rad(tilt)), CFrame.identity)
		return p
	end
	local dark = Color3.fromRGB(20, 20, 20)
	local face = {
		feature("FaceLeft", Vector3.new(0.09, 0.2, 0.06), dark, -0.2, 0.12, 0, false),
		feature("FaceRight", Vector3.new(0.09, 0.2, 0.06), dark, 0.2, 0.12, 0, false),
		feature("Mouth", Vector3.new(0.4, 0.05, 0.06), dark, 0, -0.22, 0, false),
	}
	local eyes = {
		feature("EyeLeft", Vector3.new(0.4, 0.24, 0.12), Config.Look.Hot, -0.27, 0.12, 24, true),
		feature("EyeRight", Vector3.new(0.4, 0.24, 0.12), Config.Look.Hot, 0.27, 0.12, -24, true),
	}

	local outline = Instance.new("Highlight")
	outline.FillColor = Config.Look.Green
	outline.FillTransparency = 1
	outline.OutlineColor = Config.Look.Green
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Enabled = false
	outline.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = model
	Instance.new("Animator").Parent = humanoid

	model.PrimaryPart = root
	return {
		model = model,
		root = root,
		height = 3,
		colors = colors,
		limbs = limbs,
		eyes = eyes,
		face = face,
		joints = joints,
		emblem = makeEmblem(torso),
		outline = outline,
	}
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
	return { model = model, root = root, height = height }, headY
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

-- World positions of the hero's right and left hands, for R15 and R6
function Stage.hands(hero: Actor): (Vector3, Vector3)
	local function palm(r15: string, r6: string): Vector3
		local part = hero.model:FindFirstChild(r15) or hero.model:FindFirstChild(r6)
		if part and part:IsA("BasePart") then
			return (part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)).Position
		end
		return hero.root.Position
	end
	return palm("RightHand", "Right Arm"), palm("LeftHand", "Left Arm")
end

function Stage.show(instance: Instance, visible: boolean)
	local parent = if visible then folder else nil
	if instance.Parent ~= parent then
		instance.Parent = parent
	end
end

-- Built once and reused on later activations.
function Stage.prepare()
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "OverrideSet"
		folder = created
		for index = 1, Config.Dummies.Count do
			dummies[index] = makeDummy(index)
		end
	end
end

function Stage.dummies(): { Dummy }
	return dummies
end

function Stage.open()
	local character = Players.LocalPlayer.Character :: Model
	local hero, headY = cloneHero(character)

	Stage.prepare()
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
local blocks: { Frame } = {}
local blockTick = -1
local random = Random.new(23)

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
		for index = 1, 24 do
			local color = if index % 4 == 0 then Color3.new(0, 0, 0) else Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.2, 0.75))
			local block = fill("Block", color, 1)
			block.Visible = false
			block.Parent = created
			blocks[index] = block
		end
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

-- Small blocks that jump a few times a second. They cover little of the screen
-- at once, so this never becomes a full-screen flash.
local function updateBlocks(t: number)
	local amount = 0
	for _, item in Config.ScreenGlitches do
		if t >= item.From and t < item.To then
			amount = item.Amount
		end
	end
	local tick = if amount > 0 then math.floor(t * 10) else -1
	if tick == blockTick then
		return
	end
	blockTick = tick
	for index, block in blocks do
		block.Visible = index <= amount * #blocks
		if block.Visible then
			block.Position = UDim2.fromScale(random:NextNumber(-0.05, 0.95), random:NextNumber(0, 0.97))
			block.Size = UDim2.fromScale(random:NextNumber(0.02, 0.2), random:NextNumber(0.006, 0.035))
		end
	end
end

function Overlay.update(t: number, shotName: string)
	-- Hard cut to black, then a quick reveal.
	black.BackgroundTransparency = Ease.span(t, 0.1, 0.3)

	updateBlocks(t)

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
	require(script.Parent.Tracks.Terminals),
	require(script.Parent.Tracks.Traces),
	require(script.Parent.Tracks.Rigs),
	require(script.Parent.Tracks.Collapse),
	require(script.Parent.Tracks.Skull),
	require(script.Parent.Tracks.Explosion),
	require(script.Parent.Tracks.Hero),
	require(script.Parent.Tracks.Tendrils), -- after Hero, because it follows the hand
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
	Stage.prepare()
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
				local shot = Shots.find(shots, t)
				local view, fov = Shots.sample(shot, t)
				ctx.camera = origin * view * Shots.shake(t)
				camera.CFrame = ctx.camera
				for _, track in tracks do
					track.update(ctx, t)
				end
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
made.Terminals = make("ModuleScript", "Terminals", tracks, [==[
--!strict
-- HACK: the floating keyboard and three angular holographic screens.

local Config = require(script.Parent.Parent.Config)
local Draw = require(script.Parent.Parent.Draw)
local Glitch = require(script.Parent.Parent.Glitch)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Terminals = {}

local PIXELS = 200 -- per stud; high, because the camera ends up very close
local KEY_ROWS, KEY_COLUMNS = 4, 11
local random = Random.new(3)

type Panel = { part: Part, canvas: Draw.Canvas }
type Key = { part: BasePart, home: CFrame }

local folder: Folder? = nil
local main: Panel, list: Panel, channels: Panel
local keyboard: Part
local keys: { Key } = {}
local enter: Key
local glitch: any

local linkedLine: TextLabel, prompt: TextLabel, readout: TextLabel, ready: TextLabel
local cursor: Frame
local boundRows: { TextLabel } = {}
local bars: { Frame } = {}

local idle = Color3.fromRGB(0, 48, 24) -- a key at rest
local green, dim, hot = Config.Look.Green, Config.Look.Green:Lerp(Color3.new(0, 0, 0), 0.55), Config.Look.Hot

local function makePanel(parent: Instance, name: string, width: number, height: number, title: string): Panel
	local part = Make.part(name, Vector3.new(width, height, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- the side facing the hero
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Parent = part
	part.Parent = parent

	local w, h = width * PIXELS, height * PIXELS
	local canvas = { parent = gui, width = w, height = h }
	Draw.box(canvas, 12, 12, w - 24, h - 24, Color3.fromRGB(0, 10, 5), 0.06)
	-- Outline with cut corners
	Draw.outline(canvas, { 34, 4, w - 110, 4, w - 5, 100, w - 5, h - 4, 84, h - 4, 5, h - 90, 5, 42, 34, 4 }, 6, green)
	Draw.line(canvas, 8, 78, w - 34, 78, 3, green)
	Draw.text(canvas, 40, 18, title, 40, green)
	for i = 0, 5 do
		local x = w - 270 + i * 26
		Draw.line(canvas, x, 60, x + 18, 26, 12, green)
	end
	return { part = part, canvas = canvas }
end

local function buildMain(parent: Instance)
	main = makePanel(parent, "MainScreen", 6, 2.7, "01 // LOCAL  :  OPERATOR")
	local c = main.canvas
	local w = c.width
	Draw.text(c, 60, 98, "~ NEURAL LINK  /  REMOTE", 52, green)
	linkedLine = Draw.text(c, 60, 168, "OK   05/05   LINKED", 52, hot)
	Draw.line(c, 10, 240, w - 10, 240, 2, dim)
	prompt = Draw.text(c, 60, 256, ">", 96, hot)
	cursor = Draw.box(c, 0, 268, 40, 84, hot)

	for i = 0, 3 do
		Draw.line(c, 24, 110 + i * 62, 24, 144 + i * 62, 6, green)
	end
	for i = 0, 48 do
		Draw.line(c, 62 + i * 22, 384, 62 + i * 22, if i % 5 == 0 then 416 else 406, 3, green)
	end
	for i = 0, 3 do
		Draw.line(c, 62 + i * 275, 434, 300 + i * 275, 434, 4, green)
	end
	Draw.line(c, 70, 460, w - 10, 460, 2, dim)
	for i = 0, 15 do
		Draw.line(c, w - 44, 130 + i * 19, w - 18, 130 + i * 19, 3, dim)
	end
	local x = 340
	for _ = 1, 34 do
		local width = random:NextInteger(2, 9)
		Draw.box(c, x, 476, width, 34, dim)
		x += width + random:NextInteger(3, 9)
	end
	ready = Draw.text(c, 100, 474, "READY", 32, green)
	readout = Draw.text(c, w - 190, 474, "", 32, green)
end

local function buildSides(parent: Instance)
	list = makePanel(parent, "RigList", 3.6, 2, "02 // RIGS")
	for index = 1, Config.Dummies.Count do
		boundRows[index] = Draw.text(list.canvas, 50, 90 + (index - 1) * 52, string.format("RIG_%02d  //  BOUND", index), 42, green)
	end
	channels = makePanel(parent, "Channels", 2.4, 2, "03 // CHANNELS")
	for index = 1, 12 do
		local bar = Draw.box(channels.canvas, 40 + (index - 1) * 33, 350, 22, 200, green)
		bar.AnchorPoint = Vector2.new(0, 1)
		bars[index] = bar
	end
end

local function buildKeyboard(parent: Instance)
	keyboard = Make.part("Keyboard", Vector3.new(3, 0.08, 1.2), Color3.fromRGB(0, 235, 130), Enum.Material.Neon)
	local glow = Instance.new("PointLight")
	glow.Color = green
	glow.Brightness = 1.5
	glow.Range = 7
	glow.Shadows = false
	glow.Parent = keyboard
	keyboard.Parent = parent

	local tray = Make.part("Tray", Vector3.new(2.7, 0.03, 0.94), Color3.fromRGB(0, 10, 5))
	tray.Parent = parent
	table.insert(keys, { part = tray, home = CFrame.new(0, 0.05, 0) })
	local function key(x: number, z: number, width: number): Key
		local part = Make.part("Key", Vector3.new(width, 0.05, 0.16), idle, Enum.Material.Neon)
		part.Parent = parent
		local made = { part = part, home = CFrame.new(x, 0.09, z) }
		table.insert(keys, made)
		return made
	end
	for row = 1, KEY_ROWS do
		for column = 1, KEY_COLUMNS do
			key(-1.2 + (column - 1) * 0.21, -0.33 + (row - 1) * 0.22, 0.15)
		end
	end
	enter = key(1.18, 0, 0.26) -- the hero's right-hand side
end

function Terminals.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Terminals"
	folder = created
	buildMain(created)
	buildSides(created)
	buildKeyboard(created)
	glitch = Glitch.new(created, if low then 14 else 34, 3)
end

function Terminals.open(ctx: any)
	Terminals.prepare(ctx.low)
	local origin = Stage.origin()
	local s = ctx.headY / 4.5
	local function at(x: number, y: number, z: number, yaw: number): CFrame
		return origin * CFrame.new(x * s, y * s, z * s) * CFrame.Angles(0, math.rad(yaw), 0)
	end
	main.part.CFrame = at(-3.1, 3.4, -5.1, -8)
	list.part.CFrame = at(-10.3, 3.1, -6.6, 35)
	channels.part.CFrame = at(2, 2.2, -4, -25) * CFrame.Angles(math.rad(-30), 0, 0)
	keyboard.CFrame = at(0, 2.6, -1.9, 0) * CFrame.Angles(math.rad(12), 0, 0)
	for _, key in keys do
		key.part.CFrame = keyboard.CFrame * key.home
	end
end

local function setText(label: TextLabel, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

local pressed: Key? = nil

local function press(key: Key?)
	if key == pressed then
		return
	end
	if pressed then
		pressed.part.Color = idle
		pressed.part.CFrame = keyboard.CFrame * pressed.home
	end
	pressed = key
	if key then
		key.part.Color = hot
		key.part.CFrame = keyboard.CFrame * key.home * CFrame.new(0, -0.025, 0)
	end
end

-- How much of `word` has been typed. Also returns the time since the latest letter.
local function typed(word: string, start: number, step: number, t: number): (string, number)
	local count = math.clamp(math.floor((t - start) / step) + 1, 0, #word)
	return string.sub(word, 1, count), t - (start + (count - 1) * step)
end

function Terminals.update(_ctx: any, t: number)
	local shown = t < Config.Beats.Dive
	Stage.show(folder :: Folder, shown)
	if not shown then
		glitch:hide()
		return
	end

	-- The first word is typed and entered, the reply appears, then the second.
	local typing = Config.Typing
	local second = t >= typing.LinkedAt
	local word, start, step = typing.First, typing.FirstAt, typing.FirstStep
	if second then
		word, start, step = typing.Second, typing.SecondAt, typing.SecondStep
	end
	local text, sinceKey = typed(word, start, step, t)
	setText(prompt, "> " .. text)
	linkedLine.Visible = second
	cursor.Position = UDim2.fromScale((74 + prompt.TextBounds.X) / main.canvas.width, cursor.Position.Y.Scale)
	-- Solid while typing, a slow blink while waiting.
	cursor.Visible = sinceKey < 0.25 or math.floor(t * 4) % 2 == 0
	setText(ready, if t >= typing.EnterAt then "SEND" else "READY")
	setText(readout, string.format("%05.2f", (t * 31.7) % 100))

	for index, row in boundRows do
		row.Visible = t >= typing.BoundAt + (index - 1) * typing.BoundStep
	end
	local beat = math.floor(t * 10)
	for index, bar in bars do
		local level = 0.5 + 0.5 * math.noise(index * 0.7, beat * 0.35, 4) * 1.6
		bar.Size = UDim2.fromScale(bar.Size.X.Scale, math.clamp(level, 0.08, 1) * 0.6)
	end

	-- Light the key being pressed
	if t >= typing.EnterAt then
		press(enter)
	elseif #text > 0 and sinceKey < step * 0.7 then
		press(keys[2 + (string.byte(text, #text) * 7 + #text * 5) % (KEY_ROWS * KEY_COLUMNS)])
	else
		press(nil)
	end

	-- The screens tear into view, and again as Enter is hit.
	local strength = math.max(1 - t / 0.75, if t >= typing.EnterAt then 0.7 else 0)
	glitch:draw(main.part.CFrame * CFrame.new(0, 0, 0.3), Vector3.new(8, 3.4, 1.5), strength, t)
end

function Terminals.close()
	press(nil)
	glitch:hide()
end

return Terminals
]==])
made.Traces = make("ModuleScript", "Traces", tracks, [==[
--!strict
-- TRACES: five white-hot lines that run along circuit paths, one to each dummy,
-- each arriving exactly as that dummy is taken over. Also the speed lines.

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
	bits: { { part: BasePart, at: number, drift: Vector3 } },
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
	local target = Stage.dummyHome(index).Position
	local x = (index - (Config.Dummies.Count + 1) / 2) * 0.8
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

	for index = 1, Config.Dummies.Count do
		local points = route(index)
		local marks = { 0 }
		for i = 2, #points do
			marks[i] = marks[i - 1] + (points[i] - points[i - 1]).Magnitude
		end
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
				at = random:NextNumber(0.1, 0.95) * marks[#marks],
				drift = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(1, 4), random:NextNumber(-2, 2)),
			}
		end
		paths[index] = {
			points = points,
			marks = marks,
			length = marks[#marks],
			core = strips(created, #points - 1, 0.2, look.Green, 0),
			tail = strips(created, #points - 1, 0.32, look.Hot, 0),
			halo = strips(created, #points - 1, 1.3, look.Green, 0.72),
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
end

function Traces.update(ctx: any, t: number)
	local beats = Config.Beats
	local origin = Stage.origin()

	-- After the takeover the lines stay on the floor and slowly fade.
	local fade = Ease.span(t, beats.Charge, beats.SkullForms)
	local coreColor = Config.Look.Green:Lerp(Color3.new(0, 0, 0), fade)

	for index, path in paths do
		local hit = beats.Takeover + (index - 1) * Config.TakeoverStep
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
]==])
made.Rigs = make("ModuleScript", "Rigs", tracks, [==[
--!strict
-- The five dummies: where they are, how they move, and the takeover effect.

local Config = require(script.Parent.Parent.Config)
local Draw = require(script.Parent.Parent.Draw)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glitch = require(script.Parent.Parent.Glitch)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Rigs = {}

local beats = Config.Beats
local ARMY_SPACING = 4
local ARMY_Z = 2
local SCAN_START, SCAN_END = 0, 0.15 -- seconds after a dummy is hit

type Effect = {
	bracket: BillboardGui,
	bracketPart: Part,
	bar: Part,
	flare: any,
	glitch: any,
	shells: { { part: Part, body: BasePart } },
	stage: number?, -- 0 normal, 1 head converted, 2 fully converted
}

local folder: Folder? = nil
local effects: { Effect } = {}

local function makeBracket(parent: Instance): (Part, BillboardGui)
	local part = Make.part("Bracket", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 2.5
	gui.Enabled = false
	gui.Parent = part
	part.Parent = parent
	local w, h = 100, 124
	local canvas = { parent = gui, width = w, height = h }
	local green = Config.Look.Green
	-- Four corners, each with a diagonal cut
	for _, flipX in { false, true } do
		for _, flipY in { false, true } do
			local points = { 2, 34, 2, 13, 13, 2, 32, 2 }
			for i = 1, #points, 2 do
				if flipX then
					points[i] = w - points[i]
				end
				if flipY then
					points[i + 1] = h - points[i + 1]
				end
			end
			Draw.outline(canvas, points, 2.2, green)
		end
	end
	Draw.line(canvas, 44, 2, 56, 2, 3, Config.Look.Hot)
	Draw.line(canvas, 44, h - 2, 56, h - 2, 3, Config.Look.Hot)
	return part, gui
end

function Rigs.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "RigEffects"
	folder = created
	for index, dummy in Stage.dummies() do
		local part, gui = makeBracket(created)
		local bar = Make.part("ScanBar", Vector3.new(4.2, 0.1, 1.7), Config.Look.Hot, Enum.Material.Neon)
		local shells = {}
		for i, body in dummy.limbs do
			shells[i] = { part = Make.part("Shell", body.Size, Config.Look.Green, Enum.Material.Neon), body = body }
		end
		effects[index] = {
			bracket = gui,
			bracketPart = part,
			bar = bar,
			flare = Flare.new(created),
			glitch = Glitch.new(created, if low then 12 else 32, 2.6),
			shells = shells,
		}
	end
end

function Rigs.open(ctx: any)
	Rigs.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
end

-- Where a dummy stands (set space), or nil while it is out of the scene.
function Rigs.position(index: number, t: number): CFrame?
	local home = Stage.dummyHome(index)
	if t >= beats.Army then
		-- They fill in from the right of the picture to the left.
		if t < Config.ArmyFirst + (index - 1) * Config.ArmyStep then
			return nil
		end
		return CFrame.new((index - (Config.Dummies.Count + 1) / 2) * ARMY_SPACING, 0, ARMY_Z)
	elseif t >= beats.SkullForms then
		return nil
	elseif t < beats.Pull then
		return home
	end
	local lift = Ease.outCubic(Ease.span(t, beats.Pull, beats.Collapse)) * 6
	local lifted = home.Position + Vector3.new(0, lift, 0)
	-- Rush upward first, then spiral in to the point where the skull will form.
	local collapse = Ease.span(t, beats.Collapse, beats.SkullForms)
	local gather = collapse ^ 3
	local angle = gather * math.pi * 1.5 + index * math.pi * 2 / Config.Dummies.Count
	local swirl = Vector3.new(math.cos(angle), math.sin(angle), 0) * math.sin(gather * math.pi) * 4
	local target = Config.Skull.Center - Vector3.new(0, 3, 0)
	local across = Ease.mix(lifted, target, gather)
	local height = Ease.mix(lifted.Y, target.Y, Ease.outCubic(collapse))
	return CFrame.new(Vector3.new(across.X, height, across.Z) + swirl) * home.Rotation * CFrame.Angles(0, 0, gather * 6)
end

-- Angles in degrees: arms and legs out to the side, head tipped forward.
local function pose(dummy: any, arms: number, legs: number, head: number)
	local joints = dummy.joints
	local function turn(name: string, offset: CFrame)
		local joint = joints[name]
		local wanted = joint.rest * offset
		if joint.motor.C0 ~= wanted then
			joint.motor.C0 = wanted
		end
	end
	turn("Right Shoulder", CFrame.Angles(math.rad(-arms), 0, 0))
	turn("Left Shoulder", CFrame.Angles(math.rad(-arms), 0, 0))
	turn("Right Hip", CFrame.Angles(math.rad(-legs), 0, 0))
	turn("Left Hip", CFrame.Angles(math.rad(-legs), 0, 0))
	turn("Neck", CFrame.Angles(math.rad(head), 0, 0))
end

local function setStage(dummy: any, effect: Effect, stage: number)
	if effect.stage == stage then
		return
	end
	effect.stage = stage
	local hacked = stage >= 1
	for part, color in dummy.colors do
		local converted = stage == 2 or (hacked and part.Name == "Head")
		part.Color = if converted then Config.Look.HackedBody else color
	end
	for _, part in dummy.eyes do
		part.Transparency = if hacked then 0 else 1
	end
	for _, part in dummy.face do
		part.Transparency = if hacked then 1 else 0
	end
	dummy.emblem.Enabled = stage == 2
end

local function updateRig(dummy: any, effect: Effect, index: number, t: number)
	local origin = Stage.origin()
	local feet = Rigs.position(index, t)
	-- In COLLAPSE the body gives way to flying slices.
	local tearing = t >= beats.Collapse and t < beats.SkullForms
	Stage.show(dummy.model, feet ~= nil and not (tearing and t >= beats.Collapse + 0.35))
	if not feet then
		effect.glitch:hide()
		effect.flare:hide()
		effect.bracket.Enabled = false
		dummy.outline.Enabled = false
		return
	end

	local age = t - (beats.Takeover + (index - 1) * Config.TakeoverStep)
	local arrival = if t >= beats.Army then t - (Config.ArmyFirst + (index - 1) * Config.ArmyStep) else math.huge
	-- 1 at the moment of a hit or arrival, falling to 0.
	local shock = if age >= 0 then math.max(1 - age / 0.42, 0) else 0
	shock = math.max(shock, 1 - arrival / 0.4, 0)

	-- Jerk: arms thrown out, head back, body shoved sideways
	local floating = Ease.span(t, beats.Pull, beats.Pull + 0.4) * (if t < beats.Army then 1 else 0)
	local kick = math.sin(math.min(shock, 1) * math.pi * 0.5)
	local relaxed = if age > 0.4 then 9 else 0
	pose(dummy, relaxed + kick * 62 + floating * 45, kick * 8 + floating * 14, -kick * 24 + floating * 18)
	local shove = CFrame.identity
	if shock > 0 then
		local jolt = math.noise(t * 17, index * 3.1) * shock
		shove = CFrame.new(jolt * 0.9, 0, 0) * CFrame.Angles(kick * -0.12, 0, jolt * 0.25)
	end
	Stage.place(dummy, feet * shove)

	-- Scan bar sweeps from head to feet; everything above it has been converted.
	local scan = Ease.span(age, SCAN_START, SCAN_END)
	local scanning = scan > 0 and scan < 1
	local middle = origin * feet * CFrame.new(0, 2.6, 0)
	local barY = 5.3 - scan * 5.4
	Stage.show(effect.bar, scanning)
	if scanning then
		effect.bar.CFrame = origin * feet * CFrame.new(0, barY, 0)
		effect.flare:set(effect.bar.Position, 13, 0.7)
	else
		effect.flare:hide()
	end
	setStage(dummy, effect, if scan >= 1 then 2 elseif scan > 0.18 then 1 else 0)
	local shellColor = Config.Look.Green:Lerp(Config.Look.HackedBody, Ease.span(scan, 0.35, 1) * 0.85)
	for _, shell in effect.shells do
		local body = shell.body
		local size = body.Size
		local top = body.Position.Y - origin.Position.Y + size.Y / 2 - feet.Position.Y
		local covered = math.clamp((top - barY) / size.Y, 0, 1)
		local shown = scanning and covered > 0.02
		Stage.show(shell.part, shown)
		if shown then
			shell.part.Size = Vector3.new(size.X + 0.05, size.Y * covered, size.Z + 0.05)
			shell.part.CFrame = body.CFrame * CFrame.new(0, size.Y * (1 - covered) / 2, 0)
			shell.part.Color = shellColor
		end
	end

	-- Green outline once converted, with a solid flash of green on arrival in the army
	dummy.outline.Enabled = scan >= 1
	dummy.outline.FillTransparency = if arrival < 0.45 then 0.15 + 0.85 * arrival / 0.45 else 1

	effect.glitch:draw(middle, Vector3.new(6, 5.6, 2.4), if tearing then 1 else math.min(shock * 1.3, 1), t + index * 0.013)

	-- Targeting bracket snaps down onto the dummy, holds, and vanishes
	local since = math.min(age, arrival)
	if t >= beats.Army then
		since = arrival
	end
	local framed = since > -0.12 and since < 0.4
	effect.bracket.Enabled = framed
	if framed then
		local zoom = 1 + 0.8 * (1 - Ease.outCubic(Ease.span(since, -0.12, 0.06)))
		effect.bracketPart.CFrame = middle
		effect.bracket.Size = UDim2.fromScale(5.4 * zoom, 6.7 * zoom)
	end
end

function Rigs.update(ctx: any, t: number)
	for index, dummy in ctx.dummies do
		updateRig(dummy, effects[index], index, t)
	end
end

function Rigs.close()
	for index, effect in effects do
		effect.glitch:hide()
		effect.flare:hide()
		effect.bracket.Enabled = false
		effect.bar.Parent = nil
		for _, shell in effect.shells do
			shell.part.Parent = nil
		end
		setStage(Stage.dummies()[index], effect, 0)
	end
end

return Rigs
]==])
made.Collapse = make("ModuleScript", "Collapse", tracks, [==[
--!strict
-- COLLAPSE and SKULL FORMS: long crossing light streaks burst from the dummies,
-- spiral to one point, then weave across the edge where the skull is being built.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Collapse = {}

local beats = Config.Beats
type Streak = { rig: number, spread: Vector3, weave: Vector3, tilt: number, spin: number, born: number }

local folder: Folder? = nil
local parts: { BasePart } = {}
local streaks: { Streak } = {}
local frames: { CFrame } = {}
local glints: { any } = {}
local away: CFrame
local random = Random.new(53)

function Collapse.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Collapse"
	folder = created
	away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0))
	local look = Config.Look
	for index = 1, if low then 35 else 95 do
		local color = if index % 3 == 0 then look.Hot else look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.5))
		local part = Make.part("Streak", Vector3.new(random:NextNumber(4, 15), random:NextNumber(0.05, 0.12), 0.05), color, Enum.Material.Neon)
		part.CFrame = away
		part.Parent = created
		parts[index] = part
		streaks[index] = {
			rig = (index - 1) % Config.Dummies.Count + 1,
			spread = Vector3.new(random:NextNumber(-3.5, 3.5), random:NextNumber(-3, 3.5), random:NextNumber(-2, 2)),
			weave = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-3.5, 2), random:NextNumber(0, 3)),
			tilt = math.rad(random:NextNumber(-26, 26)),
			spin = random:NextNumber(-1.2, 1.2),
			born = beats.Collapse + random:NextNumber(0, 0.3),
		}
	end
	for index = 1, 6 do
		glints[index] = Flare.new(created, true)
	end
end

function Collapse.open(ctx: any)
	Collapse.prepare(ctx.low)
end

local function hide()
	for _, glint in glints do
		glint:hide()
	end
end

function Collapse.update(_ctx: any, t: number)
	local done = beats.SkullAwakens
	local active = t >= beats.Collapse and t < done
	Stage.show(folder :: Folder, active)
	if not active then
		hide()
		return
	end
	local origin = Stage.origin()
	local gather = Ease.span(t, beats.Collapse, beats.SkullForms)
	local forming = Ease.span(t, beats.SkullForms, done)
	local skull = Config.Skull
	-- The height the skull has been built down to
	local edge = Vector3.new(0, skull.Center.Y + skull.Height * (0.5 - forming), skull.Center.Z + 9)
	local blend = Ease.inOut(Ease.span(t, beats.SkullForms - 0.05, beats.SkullForms + 0.12))
	local leaving = Ease.span(t, done - 0.12, done)

	for index, streak in streaks do
		if t < streak.born then
			frames[index] = away
			continue
		end
		local feet = Rigs.position(streak.rig, math.min(t, beats.SkullForms - 0.001))
		local position = edge
		if feet then
			position = feet.Position + Vector3.new(0, 2.6, 0) + streak.spread * (1.25 - gather * 0.7)
		end
		local angle = t * 3 * streak.spin
		local weave = Vector3.new(streak.weave.X * math.cos(angle), streak.weave.Y, streak.weave.Z)
		position = Ease.mix(position, edge + weave, blend)
		if leaving > 0 then
			position += Vector3.new(math.sign(streak.weave.X) * leaving * 45, 0, 0)
		end
		frames[index] = origin * CFrame.new(position) * CFrame.Angles(0, streak.spin * 0.3, streak.tilt + streak.spin * gather * 0.8)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	for index, glint in glints do
		local angle = t * 4 + index * 1.05
		local around = Vector3.new(math.cos(angle) * 8, math.sin(angle * 1.7) * 2 - 1, 1.5)
		local position = edge + around
		if blend < 1 then
			local feet = Rigs.position((index - 1) % Config.Dummies.Count + 1, math.min(t, beats.SkullForms - 0.001))
			if feet then
				position = Ease.mix(feet.Position + Vector3.new(math.sin(angle), 3, 1), position, blend)
			end
		end
		glint:set(origin * position, 3.2 * (1 - leaving), 3.2)
	end
end

function Collapse.close()
	hide()
end

return Collapse
]==])
made.Skull = make("ModuleScript", "Skull", tracks, [==[
--!strict
-- The giant skull. It is a stack of horizontal slices. Each slice is a ring of
-- small flat panels covered in characters, and the brightness of every character
-- draws the brow, eye sockets, nose, cheeks and teeth.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Stage = require(script.Parent.Parent.Stage)

local Skull = {}

local beats = Config.Beats
local HEIGHT = Config.Skull.Height
local PIXELS = 40
local LEAN = math.rad(13) -- tips the face down toward the camera
local GLYPHS = string.split("0123456789ABCDEFXZ#$%*+=?", "")
local EYE = { x = 4.6, v = 0.47 }

-- Half-width of the skull (studs) from the top (0) to the chin (1)
local OUTLINE = {
	{ 0, 3 }, { 0.04, 6 }, { 0.1, 8.5 }, { 0.2, 10.4 }, { 0.32, 11 }, { 0.44, 10.5 },
	{ 0.55, 10.5 }, { 0.62, 9.6 }, { 0.7, 8.3 }, { 0.8, 7.5 }, { 0.9, 6.3 }, { 1, 4.2 },
}

type Piece = { position: Vector3, rotation: CFrame, slice: number, fling: Vector3 }

local folder: Folder? = nil
local parts: { BasePart } = {}
local pieces: { Piece } = {}
local frames: { CFrame } = {}
local cores: { BasePart } = {}
local sliceCount = 0
local slide: { number } = {}
local shownSlice: { boolean } = {}
local eyes: { any } = {}
local lamp: Part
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
	local ey = (v - EYE.v + (side - EYE.x) * 0.012) / 0.075
	local eye = ex * ex + ey * ey
	if eye < 1 then
		return 0
	elseif eye < 1.5 then
		return if ey < 0 then 1 else 0.75 -- heavy brow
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
	if side < 7.2 and g > 0.715 and g < 0.895 then
		if g > 0.795 and g < 0.815 then
			return 0
		end
		return if side % 1.25 < 0.25 then 0.08 else 1
	end

	-- Hollow cheeks
	local cx, cy = (side - 7.6) / 2, (v - 0.69) / 0.055
	if cx * cx + cy * cy < 1 then
		return 0.1
	end

	-- Plain bone: brighter toward the middle and the cheekbones, darker at the rim
	local rim = side / halfWidth(v)
	local bone = 0.62 - rim * rim * 0.32
	if v > 0.53 and v < 0.62 and side > 4 then
		bone += 0.3
	end
	return bone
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

local function add(part: BasePart, position: Vector3, rotation: CFrame, slice: number)
	table.insert(parts, part)
	table.insert(pieces, {
		position = position,
		rotation = rotation,
		slice = slice,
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
				gui.Brightness = 1.5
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
				add(panel, middle, CFrame.lookAt(Vector3.zero, outward), slice)
			end
		end
	end

	eyes = { Flare.new(created, true), Flare.new(created, true) }
	lamp = Make.part("SkullLight", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = Config.Look.Green
	glow.Brightness = 3
	glow.Range = 45
	glow.Shadows = false
	glow.Parent = lamp
	lamp.Parent = created
end

function Skull.open(ctx: any)
	Skull.prepare(ctx.low)
	lastTick = -1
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
			burst = 1 - age / 0.28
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
		if burst > 0 then
			if jump then
				if slice == 1 or random:NextNumber() < 0.45 then
					band = if random:NextNumber() < 0.6 then random:NextNumber(-3.2, 3.2) else 0
				end
				slide[slice] = band * burst
			end
		elseif arriving > 0 then
			slide[slice] = arriving * (if slice % 2 == 0 then 16 else -16)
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
		eyes[1]:hide()
		eyes[2]:hide()
		return
	end
	updateSlices(t)

	-- Swelling pushes the pieces apart, so light leaks out through the cracks.
	local swell = Ease.inQuad(Ease.span(t, beats.SkullSwell, beats.Snap))
	local scale = 1 + 0.14 * swell
	local coreColor = Color3.new(0, 0, 0):Lerp(Config.Look.Green, swell * 0.8)
	for _, core in cores do
		if core.Color ~= coreColor then
			core.Color = coreColor
		end
	end

	local base = Skull.frame()
	local blast = math.max(t - beats.Explosion, 0)
	for index, piece in pieces do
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
	if age >= 0 and blast == 0 then
		size = 7 * Ease.outCubic(math.min(age / 0.08, 1)) + 13 * math.exp(-age * 7) + math.sin(t * 5) * 0.4 + swell * 5
	end
	local y = (0.5 - EYE.v) * HEIGHT * scale
	for side, eye in eyes do
		local x = EYE.x * (if side == 1 then -1 else 1) * scale
		eye:set(base * Vector3.new(x + (slide[math.ceil(EYE.v * sliceCount)] or 0), y, 9 * scale), size, size)
	end
	lamp.CFrame = if size > 0 then base * CFrame.new(0, -4, 16) else away
end

function Skull.close()
	for _, eye in eyes do
		eye:hide()
	end
end

return Skull
]==])
made.Explosion = make("ModuleScript", "Explosion", tracks, [==[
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
]==])
made.Hero = make("ModuleScript", "Hero", tracks, [==[
--!strict
-- Your avatar's copy. For now it only walks; pass 5 adds the animations.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Stage = require(script.Parent.Parent.Stage)

local Hero = {}

function Hero.open(_ctx: any) end

function Hero.update(ctx: any, t: number)
	local walk = ctx.heroWalk * Ease.span(t, Config.Beats.Army, Config.Beats.Pose)
	Stage.place(ctx.hero, CFrame.new(0, 0, walk))
end

function Hero.close() end

return Hero
]==])
made.Tendrils = make("ModuleScript", "Tendrils", tracks, [==[
--!strict
-- CHARGE and PULL: glowing hands, then five crackling tendrils that arc from the
-- hero's hand to the dummies, each dummy trailing a line down to the floor.

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Tendrils = {}

local beats = Config.Beats
local RISE = { 3, 1.8, 2.6, 4, 2.4 } -- different arc heights, so they fan out

type Tendril = { core: any, crackle: any, halo: any?, leash: any }

local folder: Folder? = nil
local tendrils: { Tendril } = {}
local palms: { any } = {}
local lamp: Part

function Tendrils.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Tendrils"
	folder = created
	local look = Config.Look
	local segments = if low then 8 else 14
	for index = 1, Config.Dummies.Count do
		tendrils[index] = {
			core = Bolt.new(created, segments, 0.12, look.Hot, 0),
			crackle = Bolt.new(created, segments, 0.045, look.Green, 0),
			halo = if low then nil else Bolt.new(created, segments, 0.42, look.Green, 0.82),
			leash = Bolt.new(created, 3, 0.09, look.Green, 0.1),
		}
	end
	palms = { Flare.new(created), Flare.new(created) }
	lamp = Make.part("PalmLight", Vector3.new(0.05, 0.05, 0.05), look.Green)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = look.KeyLight
	glow.Brightness = 3
	glow.Range = 9
	glow.Shadows = false
	glow.Parent = lamp
	lamp.Parent = created
end

function Tendrils.open(ctx: any)
	Tendrils.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
end

local function hideAll()
	for _, tendril in tendrils do
		tendril.core:hide()
		tendril.crackle:hide()
		tendril.leash:hide()
		if tendril.halo then
			tendril.halo:hide()
		end
	end
	for _, palm in palms do
		palm:hide()
	end
end

function Tendrils.update(ctx: any, t: number)
	local gone = beats.Collapse + 0.3
	local active = t >= beats.Charge and t < gone
	Stage.show(folder :: Folder, active)
	if not active then
		hideAll()
		return
	end

	-- Hands: build up through CHARGE, flash on the throw, then settle
	local right, left = Stage.hands(ctx.hero)
	local charge = Ease.span(t, beats.Charge, beats.Pull)
	local throw = 1 - Ease.span(t, beats.Pull, beats.Pull + 0.35)
	local fade = 1 - Ease.span(t, beats.Collapse, gone)
	local size = (if t < beats.Pull then charge else 0.6 + throw) * fade
	palms[1]:set(right, 3.4 * size, 1.5 * size)
	palms[2]:set(left, if t < beats.Pull then 3 * size else 0, 1.3 * size)
	lamp.CFrame = CFrame.new(right)

	local hand = right - Config.SetOrigin
	for index, tendril in tendrils do
		local feet = Rigs.position(index, t)
		if feet then
			local chest = feet.Position + Vector3.new(0, 3.2, 0)
			local leave = beats.Pull + 0.03 + index * 0.02
			local reach = Ease.outCubic(Ease.span(t, leave, leave + 0.3))
			local shape = {
				from = hand,
				to = chest,
				rise = RISE[(index - 1) % #RISE + 1],
				reach = reach,
				jitter = 0.45,
				seed = index,
				thickness = fade,
			}
			tendril.core:draw(shape, t)
			if tendril.halo then
				tendril.halo:draw(shape, t)
			end
			shape.jitter = 1.5
			shape.seed = index + 20
			tendril.crackle:draw(shape, t)

			local home = Stage.dummyHome(index).Position
			tendril.leash:draw({
				from = home,
				to = feet.Position + Vector3.new(0, 0.6, 0),
				rise = 0,
				reach = if feet.Position.Y > 0.2 then 1 else 0,
				jitter = 0.08,
				seed = index + 40,
				thickness = fade,
			}, t)
		end
	end
end

function Tendrils.close()
	hideAll()
end

return Tendrils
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
print("OVERRIDE pass 4 installed. Press Play, then V.")
