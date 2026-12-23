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
local HANDOFF = [==[
-- Project notes. The same text is in HANDOFF.md.
return [=[
# OVERRIDE handoff

A 15.6-second hacker cutscene ability for Roblox, written in Luau.
Everything is in this folder on GitHub: ItsKaitoDev/AI, branch claude/eloquent-babbage-2g7zoa, folder override.

## Finished

- Pass 1: config, V key and pill, master clock, camera, cleanup. Tested in real Studio, works.
- Pass 2: room, circuit floor, code rain, lighting. Tested in real Studio, works.
- Pass 3: terminals, typing, energy lines, takeover effect.
- Pass 4: tendrils, collapse, skull, explosion.
- Character list: the cutscene takes 1 to 5 character models, R6 or R15, mixed is fine.
- Pass 5: animation, army, TV shutoff, sound player, frame rate report.
- Pass 6: real players as targets. The server picks, freezes and kills them.
- Pass 7: visual polish of every effect. Numbers are in Config.VFX. The white flash moved from 10.9 to 11.0, so the inward pull (10.9 to 11.0) shows. Checked in a simulator, not yet in real Studio.

Passes 3 to 6 pass simulated tests, but nobody has reported on them in real Studio yet.

## Installing

`install.luau` holds every script. In Studio: click Stop, paste the whole file into the Command Bar, Run, then Play and V.
Running it again replaces the scripts, including any edits made to Config in Studio. Copy your sound IDs out first,
or put them in `src/Override/Config.luau` and run `python3 build.py`.

## Every script

Paths on the left are inside `override/src`. On the right is where the installer puts them in Studio.

| File | In Studio | Job |
| --- | --- | --- |
| Server/OverrideServer.server.luau | ServerScriptService/OverrideServer | Checks activation and cooldown, picks, freezes and kills targets, always lets everyone go |
| Client/OverrideClient.client.luau | StarterPlayer/StarterPlayerScripts/OverrideClient | Pill, V key, starts the scene |
| Override/Config.luau | ReplicatedStorage/Override/Config | Every number and asset ID |
| Override/Director.luau | ReplicatedStorage/Override/Director | Master clock, start, stop, restore |
| Override/Stage.luau | ReplicatedStorage/Override/Stage | The set, who is in it, where they stand |
| Override/Actor.luau | ReplicatedStorage/Override/Actor | Copies any R6 or R15 character, adds the hacked look |
| Override/Pose.luau | ReplicatedStorage/Override/Pose | One pose format for both rig types |
| Override/TestTargets.luau | ReplicatedStorage/Override/TestTargets | Stand-in targets for testing alone in Studio |
| Override/Shots.luau | ReplicatedStorage/Override/Shots | Camera keyframes and shake |
| Override/Overlay.luau | ReplicatedStorage/Override/Overlay | Black, flashes, screen glitches, TV shutoff, test readout |
| Override/TargetScreen.luau | ReplicatedStorage/Override/TargetScreen | The message targets see while held |
| Override/Snapshot.luau | ReplicatedStorage/Override/Snapshot | Remembers and restores settings |
| Override/Strokes.luau | ReplicatedStorage/Override/Strokes | Key press times for hands and clicks |
| Override/FrameRate.luau | ReplicatedStorage/Override/FrameRate | Prints FPS after each run |
| Override/Ease, Make, Draw, Flare, Glow, Ring, Glitch, Bolt (.luau) | ReplicatedStorage/Override | Small helpers: easing, parts, screen drawing, flares, glitch bars, lightning |
| Override/Tracks/World.luau | ReplicatedStorage/Override/Tracks/World | Room, floor, lights, bloom |
| Override/Tracks/CodeRain.luau | same folder/CodeRain | Falling characters |
| Override/Tracks/Motes.luau | same folder/Motes | Specks close to the camera |
| Override/Tracks/Terminals.luau | same folder/Terminals | Keyboard, screens, typing |
| Override/Tracks/Traces.luau | same folder/Traces | Energy lines, sparks, speed lines |
| Override/Tracks/Rigs.luau | same folder/Rigs | Targets: takeover, lift, collapse, army |
| Override/Tracks/Tendrils.luau | same folder/Tendrils | Hand glow and tendrils |
| Override/Tracks/Collapse.luau | same folder/Collapse | Crossing light streaks |
| Override/Tracks/Skull.luau | same folder/Skull | Giant character skull |
| Override/Tracks/Explosion.luau | same folder/Explosion | Burst, dome, ring, debris |
| Override/Tracks/Hero.luau | same folder/Hero | Your animation, grin and finger snap |
| Override/Tracks/Sound.luau | same folder/Sound | Plays the sounds |

HANDOFF.md is also installed as ServerStorage/OVERRIDE_Handoff.
Nothing goes in ServerStorage that the game needs: that module can be deleted.

## How the master clock works

- Director.play saves the time once. Every frame it works out `t`, the seconds since then.
- Each track has `update(ctx, t)` and draws the scene for that exact `t`. Nothing waits on anything else, so a slow frame never pushes things out of step.
- Tracks can also have `prepare(low)` (build parts once, when you join), `open(ctx)` and `close()`.
- `ctx` holds folder, hero, rigs (the 1 to 5 targets), headY, heroWalk, low and camera.
- Everything the scene changes goes on an undo list. Finishing, dying, resetting or an error all run that list.
- To add an effect: make a module in Tracks, add it to the list in Director and to the list in build.py.

## How targeting and killing works

- The server does all of it (OverrideServer). The client is only told which players were picked, and copies their avatars.
- It picks the nearest living players in front of you: up to 5, within 60 studs, in a 120 degree cone. See Config.Targeting.
- Skipped: seated players, players with a ForceField (just spawned) and players already in a scene.
- Targets are anchored and their tools are put away until the explosion (10.9), then they die.
- While held, targets see Config.TargetMessage ("YOU ARE BEING OVERRIDDEN . . .").
- If you die, reset, leave or the scene breaks before the explosion, the targets are let go unharmed.
- With nobody to hit, the pill says "No target" and no cooldown is used.
- In Studio only, with nobody to hit, the scene plays on stand-ins (Config.Debug.TestAlone, TestTargets).

## How Config works

- Targeting: range, angle and the moment of the kill.
- Beats: when each part of the scene starts. TraceLaunch, TakeoverLength, ArmyFirst, ArmyLength and SnapAt fine-tune it. Shots.luau has its own times, so change both.
- Look: colors, light, glow. Quality: "Auto", "High" or "Low".
- Targets, Skull, SetOrigin: where things stand.
- Typing, Impacts, Flashes, ScreenGlitches: the smaller timed effects.
- VFX: sizes, brightness and speed of each effect, grouped by effect.
- Sounds and Images: asset IDs. Cues: when each sound plays and how loud.
- Debug: ShowReadout, TimeScale (0.25 is slow motion), StartAt (8.4 jumps to the skull), TestAlone, TestTargets. TimeScale and StartAt also move the kill, so set them back to 1 and 0 before publishing.

## Giving it real characters

    Director.play({ characterA, characterB }, function(reason) end)

- Takes any list of character models. It copies them and never changes the originals.
- Models without a HumanoidRootPart, Head or Humanoid are skipped, and so is anything after the fifth.
- Returns false if nobody usable is left. The callback runs once, after everything is restored.
- OverrideClient passes the avatars of the players the server picked, or TestTargets.get() when testing alone.
- Config.Debug.TestTargets takes "Dummy" or "Me" (a copy of your avatar).

## Asset IDs

None supplied yet, so every slot is blank and the scene is silent. No IDs were invented.

| Slot in Config | Needed for | Time |
| --- | --- | --- |
| Sounds.Hum | low looping hum | 0.0 |
| Sounds.KeyClick | one key press | 0.0 to 2.4 |
| Sounds.DiveHit | big hit | 2.7 |
| Sounds.Glitch | glitch noise | 4.4 and 6.6 |
| Sounds.SkullHit | big hit | 8.5 |
| Sounds.Snap | finger snap (extra) | 10.76 |
| Sounds.Explosion | big hit | 11.0 |
| Sounds.PoseHit | big hit | 13.7 |
| Sounds.PowerDown | old TV switching off | 15.3 |
| Images.SoftGlow | optional 256x256 soft round dot, white on transparent | all scene |
| Images.SoftStreak | optional 256x64 soft line, white on transparent | beams |
| Images.GrinFace | grinning face, only for classic heads | 10.4 |

No textures, meshes or animations are needed: they are all made in code.

## Known bugs and limits

- No known crashes. Real frame rate is unknown. After each full run the Output window prints average and slowest FPS.
- Classic (not dynamic) heads only grin if Images.GrinFace is filled in.
- Big hair, masks or helmets can cover the glowing eyes, and bulky jackets can cover the chest skull.
- Copying detailed avatars happens when V is pressed, so there may be a short hitch at the start.
- The simulator used for testing is not in this repo. It was made in the chat session and is lost when that ends.
- Only the player who pressed V sees the scene. To everyone else that player stands still.
- Teams are ignored, so teammates can be hit. Kills are not credited to anyone on a leaderboard.

## Left to do

1. Test in real Studio: "Dummy" targets, then "Me", then a list of just one.
2. Send the FPS line from Output. If it is low, reduce part counts (search for "if low then" in the Tracks).
3. Fill in the sound IDs.
4. Test with 2 or more players in Studio (Test tab, local server with 2 players).
5. Set Debug.ShowReadout to false before publishing.
]=]
]==]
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
	-- In Studio only: with nobody in front of you, play the scene on stand-ins.
	-- A published game never does this.
	TestAlone = true,
	-- The stand-ins: 1 to 5 entries.
	-- "Dummy" is a plain R6 dummy, "Me" is a copy of your own avatar.
	TestTargets = { "Dummy", "Dummy", "Dummy", "Dummy", "Dummy" },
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

	-- Light on you and the targets. The set itself is black, so it stays dark.
	Ambient = Color3.fromRGB(58, 104, 82),
	KeyLight = Color3.fromRGB(120, 255, 185),
	KeyBrightness = 1.6,
	RimLight = Color3.fromRGB(0, 255, 110),
	RimBrightness = 2.2,
	TargetLight = Color3.fromRGB(165, 255, 150),
	TargetBrightness = 1.4,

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
Config.Targets = {
	Most = 5, -- extra characters in the list are left out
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

-- WHO GETS HIT ----------------------------------------------------------------
-- The nearest living players in front of you, up to Config.Targets.Most.
-- Players who are seated, just spawned (ForceField) or already in a scene are skipped.
Config.Targeting = {
	Range = 60, -- studs
	Angle = 120, -- degrees: how wide "in front of you" is
	KillAt = Config.Beats.Explosion, -- they are held still until this moment
}

-- Shown on the targets' screens while they are held
Config.TargetMessage = "YOU ARE BEING OVERRIDDEN . . ."

-- FINE TIMING -----------------------------------------------------------------
Config.TraceLaunch = 2.75 -- the energy lines leave your feet
Config.TakeoverLength = 0.8 -- the hits are spread evenly over this long
Config.ArmyFirst = 11.9 -- first target appears behind you
Config.ArmyLength = 1.4 -- the arrivals are spread evenly over this long
Config.SnapAt = 10.76

-- What gets typed on the main screen, and when
Config.Typing = {
	First = "LINK",
	FirstAt = 0.72,
	FirstStep = 0.12,
	LinkedAt = 1.42, -- "OK 05/05 LINKED" appears, counting the real targets
	Second = "OVERRIDE",
	SecondAt = 1.7,
	SecondStep = 0.085,
	EnterAt = 2.42,
	BoundAt = 1.15, -- the rigs are listed as BOUND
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
	{ Time = 11.0, Fade = 0.45, Peak = 0.6, Color = Color3.fromRGB(225, 255, 235) },
	{ Time = 13.7, Fade = 0.4, Peak = 0.5, Color = Color3.fromRGB(0, 255, 110) },
}

-- Blocks of picture tearing across the screen. Amount 1 shows about 24 small blocks.
Config.ScreenGlitches = {
	{ From = 6.6, To = 7.0, Amount = 1 },
	{ From = 7.0, To = 7.6, Amount = 0.35 },
}

-- EFFECTS ---------------------------------------------------------------------
-- Sizes are studs, strengths are 0 to 1, times are seconds.
Config.VFX = {
	Traces = {
		CoreWidth = 0.26, -- white-hot middle of each line's head
		GlowWidth = 0.55,
		HazeWidth = 1.5, -- faint outer glow (High quality only)
		Tail = 11, -- length behind the head
		RestWidth = 0.12, -- the thin line left on the floor
		HeadSize = 4.2,
		BurstSize = 17, -- the launch burst
		SparkSpeed = 7,
		SparkLife = 0.55,
	},
	Takeover = {
		BodyClear = 0.68, -- how see-through the green body is behind the scan bar
		BodyFade = 0.28,
		BarGlow = 1.8, -- height of the trail above the scan bar
		SliceThickness = 0.055,
		PulseSize = 11, -- floor ring under each hit
		FloorGlow = 11,
		HitLight = 2.6,
	},
	Tendrils = {
		CoreWidth = 0.075,
		GlowWidth = 0.3,
		Spikes = 0.55,
		Waves = 1.1,
		Crackle = 0.3,
		Flicker = 0.3, -- 0 is steady
		HandGlow = 5.5,
		FootGlow = 11,
	},
	Collapse = {
		StreakShortest = 7,
		StreakLongest = 19,
		SliceSpread = 3.2, -- how far the body slices drift apart
		PointSize = 5.5,
	},
	Skull = {
		Bone = 0.4, -- brightness of plain bone. Lower makes the features stand out more.
		Rim = 0.55, -- extra brightness at the edges
		TextGlow = 1.6,
		EyeSize = 5.5,
		RaySize = 30,
		FloorGlow = 0.8,
	},
	Explosion = {
		PullTime = 0.1, -- the inward pull before the blast
		PullAmount = 0.35,
		CoreSize = 85, -- the soft green light
		HeartSize = 38, -- the white-hot middle
		SpikeLongest = 32,
		DomeSize = 66,
		RingSize = 88,
		Embers = 0.8, -- how fast embers drift up
		Light = 7,
	},
	Atmosphere = {
		FarRain = 0.28, -- brightness of the far code rain. The near rain is 1.
		Motes = 0.04, -- size of the specks close to the camera
		ImpactKick = 0.6, -- how much brighter your lights get on a big hit
	},
	Army = {
		EyeGlow = 2,
		FloorGlow = 15,
		ArriveFade = 0.55,
	},
	Shutoff = {
		LineGlow = 0.07, -- share of the screen height
	},
}

-- ASSETS YOU SUPPLY -----------------------------------------------------------
-- Leave "" until you have one: blank entries are skipped.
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
	Snap = "", -- 10.76 finger snap
}
Config.Images = {
	-- Optional, white on transparent. Effects work without them, but edges get softer with them.
	SoftGlow = "", -- 256x256: a round dot fading smoothly to nothing at the edges
	SoftStreak = "", -- 256x64: bright along the middle, fading to the top and bottom, ends join up
	GrinFace = "", -- grinning face for classic heads. Dynamic heads grin by themselves.
}

-- When each sound plays, and how loud (1 is normal)
Config.Cues = {
	{ Sound = "DiveHit", Time = 2.7, Volume = 1 },
	{ Sound = "Glitch", Time = 4.4, Volume = 0.7 },
	{ Sound = "Glitch", Time = 6.6, Volume = 0.8 },
	{ Sound = "SkullHit", Time = 8.5, Volume = 1 },
	{ Sound = "Snap", Time = 10.76, Volume = 1 },
	{ Sound = "Explosion", Time = 11.0, Volume = 1 },
	{ Sound = "PoseHit", Time = 13.7, Volume = 1 },
	{ Sound = "PowerDown", Time = 15.3, Volume = 0.9 },
}
Config.HumVolume = 0.35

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

-- Quick rise over `attack` seconds, then a slow fade over `fade` seconds
function Ease.pulse(age: number, attack: number, fade: number): number
	if age <= 0 or age >= attack + fade then
		return 0
	elseif age < attack then
		return Ease.outCubic(age / attack)
	end
	return (1 - (age - attack) / fade) ^ 2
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
-- Shared helpers for scenery parts (anchored, no collisions, no shadows) and beams.

local Config = require(script.Parent.Config)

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

-- A straight glowing line between two attachments, starting switched off
function Make.beam(parent: Instance, a: Attachment, b: Attachment, startWidth: number, endWidth: number, color: Color3, transparency: number): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0 = a
	beam.Attachment1 = b
	beam.Width0 = startWidth
	beam.Width1 = endWidth
	beam.Color = ColorSequence.new(color)
	beam.Transparency = NumberSequence.new(transparency)
	beam.Segments = 1
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = 3
	beam.Enabled = false
	if Config.Images.SoftStreak ~= "" then
		beam.Texture = Config.Images.SoftStreak
	end
	beam.Parent = parent
	return beam
end

-- Sets transparency only when it has changed enough to see.
function Make.fade(part: BasePart, transparency: number)
	local step = math.floor(math.clamp(transparency, 0, 1) * 20 + 0.5) / 20
	if part.Transparency ~= step then
		part.Transparency = step
	end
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

local OVAL_WIDTH = { 0.2, 0.13, 0.07 } -- share of the flare's width at most
local OVAL_LENGTH = { 4, 2.6, 1.4 } -- and at most this many times its height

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

-- One long thin ray through the point, tilted by `angle` degrees
function Flare.ray(parent: Instance, angle: number)
	local part = Make.part("Flare", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = part
	streak(gui, 0.016, 1, Config.Look.Green, angle)
	streak(gui, 0.007, 0.8, Config.Look.Hot, angle)
	part.Parent = parent
	return setmetatable({ part = part, gui = gui }, Flare)
end

function Flare.new(parent: Instance, star: boolean?)
	local ovals: { Frame } = {}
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
		streak(gui, 0.26, 1, Config.Look.Green)
		streak(gui, 0.08, 0.8, Config.Look.Hot)
		-- A soft bright point: ovals inside each other
		for index, oval in { { 0.2, 1, 0.85 }, { 0.13, 0.72, 0.6 }, { 0.07, 0.45, 0.05 } } do
			local middle = Instance.new("Frame")
			middle.AnchorPoint = Vector2.new(0.5, 0.5)
			middle.Position = UDim2.fromScale(0.5, 0.5)
			middle.Size = UDim2.fromScale(oval[1], oval[2])
			middle.BackgroundColor3 = Config.Look.Hot
			middle.BackgroundTransparency = oval[3]
			middle.BorderSizePixel = 0
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = middle
			middle.Parent = gui
			ovals[index] = middle
		end
	end
	part.Parent = parent
	return setmetatable({ part = part, gui = gui, ovals = ovals }, Flare)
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
		-- On a very wide flare the bright point stays small instead of stretching along it.
		for index, oval in self.ovals or {} do
			local across = math.min(OVAL_WIDTH[index], OVAL_LENGTH[index] * height / width)
			oval.Size = UDim2.fromScale(across, oval.Size.Y.Scale)
		end
	end
end

function Flare.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Flare
]==])
made.Glow = make("ModuleScript", "Glow", package, [==[
--!strict
-- A soft round glow: hot in the middle, green around it, fading to nothing.
-- Built from nested circles, or from one picture if Config.Images.SoftGlow is set.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Glow = {}
Glow.__index = Glow

local MANY, FEW = 18, 12 -- circles in a fine glow and in a simple one
local PEAK = 0.96 -- how solid the very middle gets
local FALLOFF = 2.6 -- higher keeps the light closer to the middle
local HOT_REACH = 0.42 -- the white-green middle, as a share of the whole

local function fillGui(gui: Instance, hot: boolean, fine: boolean): { { item: any, base: number } }
	local made = {}
	local image = Config.Images.SoftGlow
	if image ~= "" then
		local picture = Instance.new("ImageLabel")
		picture.BackgroundTransparency = 1
		picture.Size = UDim2.fromScale(1, 1)
		picture.Image = image
		picture.ImageColor3 = if hot then Config.Look.Hot else Config.Look.Green
		picture.Parent = gui
		return { { item = picture, base = 0 } }
	end
	-- Each circle adds just enough light that together they follow one smooth curve,
	-- so no single edge shows.
	local count = if fine then MANY else FEW
	local peak = if hot then PEAK else PEAK * 0.6
	local reached = 0
	for index = 1, count do
		local across = 1 - (index - 1) / count
		local wanted = peak * (1 - across + 0.5 / count) ^ FALLOFF
		local solid = (wanted - reached) / (1 - reached)
		reached = wanted
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.fromScale(across, across)
		frame.BorderSizePixel = 0
		local heat = if hot then math.clamp((HOT_REACH - across) / HOT_REACH, 0, 1) else 0
		frame.BackgroundColor3 = Config.Look.Green:Lerp(Config.Look.Hot, heat)
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = frame
		frame.Parent = gui
		made[index] = { item = frame, base = 1 - solid }
	end
	return made
end

local function create(parent: Instance, gui: any, flat: boolean, hot: boolean, fine: boolean)
	local part = Make.part("Glow", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	gui.LightInfluence = 0
	gui.Brightness = 2
	gui.Enabled = false
	gui.Parent = part
	part.Parent = parent
	return setmetatable({ part = part, gui = gui, flat = flat, layers = fillGui(gui, hot, fine), strength = -1 }, Glow)
end

-- Always faces the camera. fine uses more circles: best for big glows.
function Glow.point(parent: Instance, hot: boolean, fine: boolean)
	return create(parent, Instance.new("BillboardGui"), false, hot, fine)
end

-- Lies on the floor
function Glow.floor(parent: Instance, hot: boolean, fine: boolean)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(256, 256)
	return create(parent, gui, true, hot, fine)
end

-- size is in studs, strength is 0 to 1. tall makes an oval.
function Glow.set(self: any, position: Vector3, size: number, strength: number, tall: number?)
	local shown = size > 0.05 and strength > 0.02
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if not shown then
		return
	end
	self.part.CFrame = CFrame.new(position)
	if self.flat then
		self.part.Size = Vector3.new(size, 0.05, tall or size)
	else
		self.gui.Size = UDim2.fromScale(size, tall or size)
	end
	local step = math.floor(math.min(strength, 1) * 25 + 0.5) / 25
	if step ~= self.strength then
		self.strength = step
		for _, layer in self.layers do
			local clear = 1 - (1 - layer.base) * step
			if layer.item:IsA("ImageLabel") then
				layer.item.ImageTransparency = clear
			else
				layer.item.BackgroundTransparency = clear
			end
		end
	end
end

function Glow.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Glow
]==])
made.Ring = make("ModuleScript", "Ring", package, [==[
--!strict
-- A flat glowing circle on the floor that can grow: shockwaves and hit pulses.

local Config = require(script.Parent.Config)
local Make = require(script.Parent.Make)

local Ring = {}
Ring.__index = Ring

-- area is the widest the ring will ever get, in studs.
function Ring.new(parent: Instance, area: number, color: Color3)
	local pixels = math.clamp(1000 / area, 8, 50)
	local sheet = Make.part("RingSheet", Vector3.new(area, 0.05, area), Color3.new(0, 0, 0))
	sheet.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixels
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.Enabled = false
	gui.Parent = sheet
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.BackgroundTransparency = 1
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = circle
	local strokeLine = Instance.new("UIStroke")
	strokeLine.Color = color
	strokeLine.Parent = circle
	circle.Parent = gui
	sheet.Parent = parent
	return setmetatable({ sheet = sheet, gui = gui, circle = circle, line = strokeLine, area = area, pixels = pixels }, Ring)
end

-- position is in set space. across and thickness are studs, strength is 0 to 1.
function Ring.set(self: any, position: Vector3, across: number, thickness: number, strength: number)
	local shown = strength > 0.02 and across > 0.1
	if self.gui.Enabled ~= shown then
		self.gui.Enabled = shown
	end
	if shown then
		self.sheet.CFrame = CFrame.new(Config.SetOrigin + position)
		local share = math.min(across / self.area, 1)
		self.circle.Size = UDim2.fromScale(share, share)
		self.line.Thickness = math.max(thickness * self.pixels, 1)
		self.line.Transparency = 1 - math.min(strength, 1)
	end
end

function Ring.hide(self: any)
	if self.gui.Enabled then
		self.gui.Enabled = false
	end
end

return Ring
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
]==])
made.Pose = make("ModuleScript", "Pose", package, [==[
--!strict
-- Poses a character by bending its joints. The same pose works on R6 and R15:
-- angles are written for the body (forward, out to the side), not for one rig's joints.

local Pose = {}

type Joint = { motor: Motor6D, position: Vector3, rotation: CFrame }
export type Joints = {
	byName: { [string]: Joint },
	upper: number, -- hip to knee (R6: the whole leg)
	lower: number, -- knee to floor (R6: 0)
}

-- All angles in degrees. Anything left out is 0, which is standing straight.
export type Angles = {
	rightArm: number?, -- forward and up: 90 points ahead, 180 straight up
	rightOut: number?, -- away from the body
	rightElbow: number?,
	leftArm: number?,
	leftOut: number?,
	leftElbow: number?,
	rightLeg: number?, -- forward
	rightKnee: number?, -- negative bends it
	leftLeg: number?,
	leftKnee: number?,
	legsOut: number?,
	lean: number?, -- forward
	twist: number?, -- right shoulder forward
	nod: number?, -- positive looks up
	tilt: number?, -- head to one side
}

local FIELDS = {
	"rightArm", "rightOut", "rightElbow", "leftArm", "leftOut", "leftElbow",
	"rightLeg", "rightKnee", "leftLeg", "leftKnee", "legsOut", "lean", "twist", "nod", "tilt",
}

-- "Right Shoulder" (R6) and "RightShoulder" (R15) become the same name.
local function plainName(name: string): string
	local short = string.gsub(name, " ", "")
	return if short == "RootJoint" then "Root" else short
end

-- Newer avatars are held together by AnimationConstraints. Swap them for Motor6Ds.
local function useMotors(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("AnimationConstraint") then
			local a, b = item.Attachment0, item.Attachment1
			if a and b then
				local motor = Instance.new("Motor6D")
				motor.Name = item.Name
				motor.Part0 = a.Parent :: BasePart
				motor.Part1 = b.Parent :: BasePart
				motor.C0 = a.CFrame
				motor.C1 = b.CFrame
				motor.Parent = item.Parent
			end
			item:Destroy()
		elseif item:IsA("BallSocketConstraint") or item:IsA("NoCollisionConstraint") then
			item:Destroy()
		end
	end
end

-- `height` is the root part's height above the floor when standing.
function Pose.joints(model: Model, height: number): Joints
	useMotors(model)
	local byName: { [string]: Joint } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Motor6D") and item.Part0 and item.Part1 then
			item.Transform = CFrame.identity
			byName[plainName(item.Name)] = { motor = item, position = item.C0.Position, rotation = item.C0.Rotation }
		end
	end
	local hip, knee, root = byName.RightHip, byName.RightKnee, byName.Root
	local leg = 2
	if hip then
		leg = height + hip.position.Y
		if root then
			leg += root.position.Y - root.motor.C1.Position.Y
		end
	end
	local upper = leg
	if hip and knee then
		upper = math.clamp(hip.motor.C1.Position.Y - knee.position.Y, 0, leg)
	end
	return { byName = byName, upper = upper, lower = leg - upper }
end

function Pose.mix(a: Angles, b: Angles, u: number): Angles
	local from, to, mixed = a :: any, b :: any, {} :: any
	for _, field in FIELDS do
		local start = from[field] or 0
		mixed[field] = start + ((to[field] or 0) - start) * u
	end
	return mixed
end

function Pose.apply(joints: Joints, angles: Angles)
	local a = angles :: any
	local byName = joints.byName
	local function get(field: string): number
		return math.rad(a[field] or 0)
	end
	local function bend(name: string, rotation: CFrame, offset: Vector3?)
		local joint = byName[name]
		if joint then
			local position = if offset then joint.position + offset else joint.position
			local wanted = CFrame.new(position) * rotation * joint.rotation
			if joint.motor.C0 ~= wanted then
				joint.motor.C0 = wanted
			end
		end
	end

	local lean, twist = get("lean"), get("twist")
	local body = CFrame.Angles(0, twist, 0) * CFrame.Angles(-lean, 0, 0)
	local hasWaist = byName.Waist ~= nil
	local tallest = 0
	for _, side in { "right", "left" } do
		local name = if side == "right" then "Right" else "Left"
		local sign = if side == "right" then 1 else -1

		local arm, elbow = get(side .. "Arm"), get(side .. "Elbow")
		if not byName[name .. "Elbow"] then
			-- R6 has no elbows, so the shoulder does their bending: most of it when
			-- the arm hangs low, all of it when the arm is raised.
			local raised = math.clamp((arm - math.rad(30)) / math.rad(25), 0, 1)
			arm += elbow * (0.7 + 0.3 * raised)
		end
		bend(name .. "Shoulder", CFrame.Angles(arm, 0, 0) * CFrame.Angles(0, 0, sign * get(side .. "Out")))
		bend(name .. "Elbow", CFrame.Angles(elbow, 0, 0))

		local leg, knee, out = get(side .. "Leg"), get(side .. "Knee"), get("legsOut")
		if not byName[name .. "Knee"] then
			leg += knee / 2
			knee = 0
		end
		local hip = CFrame.Angles(leg, 0, 0) * CFrame.Angles(0, 0, sign * out)
		-- R6 leans its whole body, so its legs turn back to stay under it.
		bend(name .. "Hip", if hasWaist then hip else body:Inverse() * hip)
		bend(name .. "Knee", CFrame.Angles(knee, 0, 0))
		bend(name .. "Ankle", CFrame.Angles(-(leg + knee) * 0.8, 0, 0))
		tallest = math.max(tallest, (math.cos(leg) * joints.upper + math.cos(leg + knee) * joints.lower) * math.cos(out))
	end

	-- Sink the body until the lower foot touches the floor.
	local sink = Vector3.new(0, tallest - joints.upper - joints.lower, 0)
	bend("Root", if hasWaist then CFrame.identity else body, sink)
	bend("Waist", body)
	bend("Neck", CFrame.Angles(get("nod"), 0, 0) * CFrame.Angles(0, 0, get("tilt")))
end

return Pose
]==])
made.Actor = make("ModuleScript", "Actor", package, [==[
--!strict
-- Makes the local copies the scene uses. Works with any R6 or R15 character.
-- The original character is never changed.

local Config = require(script.Parent.Config)
local Draw = require(script.Parent.Draw)
local Pose = require(script.Parent.Pose)

local Actor = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
	headY: number, -- middle of the head above the floor
	scale: number, -- 1 is a standard R6 body
	joints: Pose.Joints,
}

-- An actor that can be taken over
export type Rig = Actor & {
	parts: { BasePart }, -- everything that shows, for fading the whole body
	limbs: { BasePart }, -- body parts except the head
	eyes: { BasePart }, -- glowing, hidden until hacked
	emblem: SurfaceGui,
	outline: Highlight,
	headSkin: { Instance }, -- turns black first
	bodySkin: { Instance },
}

-- Not wanted on a copy
local REMOVE = {
	"LuaSourceContainer", "Tool", "ForceField", "Sound", "BillboardGui", "BodyMover",
	"ParticleEmitter", "Trail", "Highlight", "BodyColors",
}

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

function Actor.usable(character: any): boolean
	if typeof(character) ~= "Instance" or not character:IsA("Model") then
		return false
	end
	local root, head = character:FindFirstChild("HumanoidRootPart"), character:FindFirstChild("Head")
	return root ~= nil
		and head ~= nil
		and root:IsA("BasePart")
		and head:IsA("BasePart")
		and character:FindFirstChildOfClass("Humanoid") ~= nil
end

function Actor.clone(character: Model, name: string): Actor
	local wasArchivable = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = wasArchivable
	model.Name = name

	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			-- First-person players have their own body hidden; the copy must show.
			item.LocalTransparencyModifier = 0
		else
			for _, class in REMOVE do
				if item:IsA(class) then
					item:Destroy()
					break
				end
			end
		end
	end

	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = model:FindFirstChild("Head") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root.Anchored = true
	model.PrimaryPart = root
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

	-- Height of the root part above the floor when standing
	local height = root.Size.Y / 2 + humanoid.HipHeight
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = model:FindFirstChild("Left Leg") :: BasePart?
		height += if leg then leg.Size.Y else 2
	end
	local headY = height + root.Size.Y / 2 + head.Size.Y / 2
	return {
		model = model,
		root = root,
		height = height,
		headY = headY,
		scale = headY / 4.5,
		joints = Pose.joints(model, height),
	}
end

local function attach(part: BasePart, to: BasePart, offset: CFrame, model: Model)
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	local weld = Instance.new("Weld")
	weld.Part0 = to
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = model
end

local function makeEmblem(model: Model, torso: BasePart): SurfaceGui
	-- On its own clear plate, so it looks the same on flat and curved chests.
	local size = math.min(torso.Size.X, 2.4)
	local plate = Instance.new("Part")
	plate.Name = "EmblemPlate"
	plate.Transparency = 1
	plate.Size = Vector3.new(size, size, 0.05)
	attach(plate, torso, CFrame.new(0, 0, -torso.Size.Z / 2 - 0.05), model)

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Emblem"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Enabled = false
	gui.Parent = plate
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

local function makeEyes(model: Model, head: BasePart): { BasePart }
	-- R6 heads are drawn by a mesh that is a different size from the part.
	local size = head.Size
	local mesh = head:FindFirstChildOfClass("SpecialMesh")
	local tall = if mesh then size.Y * 1.25 else size.Y
	local deep = if mesh then size.Y * 1.25 else size.Z
	local unit = tall / 1.25
	local eyes = {}
	for index, side in { -1, 1 } do
		local eye = Instance.new("Part")
		eye.Name = "HackedEye"
		eye.Size = Vector3.new(0.4, 0.24, 0.12) * unit
		eye.Color = Config.Look.Hot
		eye.Material = Enum.Material.Neon
		eye.Transparency = 1
		local oval = Instance.new("SpecialMesh")
		oval.MeshType = Enum.MeshType.Sphere
		oval.Parent = eye
		local place = CFrame.new(side * 0.27 * unit, 0.12 * unit, -deep * 0.465)
		attach(eye, head, place * CFrame.Angles(0, -side * 0.19, math.rad(-side * 24)), model)
		eyes[index] = eye
	end
	return eyes
end

function Actor.rig(character: Model, name: string): Rig
	local rig = Actor.clone(character, name) :: any
	local model: Model = rig.model
	local head = model:FindFirstChild("Head") :: BasePart
	local torso = (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or rig.root) :: BasePart

	-- Listed before the eyes and emblem are added, because those stay bright.
	rig.limbs, rig.headSkin, rig.bodySkin = {}, {}, {}
	for _, item in model:GetDescendants() do
		if item == head or item:IsDescendantOf(head) or item:FindFirstAncestorOfClass("Accessory") then
			table.insert(rig.headSkin, item)
		else
			table.insert(rig.bodySkin, item)
		end
		if item:IsA("BasePart") and item.Parent == model and item ~= rig.root and item ~= head and item.Size.Magnitude > 0.6 then
			table.insert(rig.limbs, item)
		end
	end

	rig.eyes = makeEyes(model, head)
	rig.emblem = makeEmblem(model, torso)
	local outline = Instance.new("Highlight")
	outline.FillColor = Config.Look.Green
	outline.FillTransparency = 1
	outline.OutlineColor = Config.Look.Green
	outline.OutlineTransparency = 0
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Enabled = false
	outline.Parent = model
	rig.outline = outline
	rig.parts = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(rig.parts, item)
		end
	end
	return rig
end

-- Turns parts of a copy into the black hacked body. The copy is thrown away
-- after the scene, so nothing has to be turned back.
function Actor.blacken(items: { Instance })
	for _, item in items do
		if item:IsA("BasePart") then
			item.Color = Config.Look.HackedBody
			item.Material = Enum.Material.SmoothPlastic
			if item:IsA("MeshPart") then
				item.TextureID = ""
			end
		elseif item:IsA("SpecialMesh") then
			item.TextureId = ""
		elseif item:IsA("Decal") then
			item.Transparency = 1
		elseif item:IsA("SurfaceAppearance") or item:IsA("Clothing") or item:IsA("ShirtGraphic") then
			item:Destroy()
		end
	end
end

return Actor
]==])
made.TestTargets = make("ModuleScript", "TestTargets", package, [==[
--!strict
-- Stand-in targets for testing alone in Studio, chosen in Config.Debug.TestTargets.

local Players = game:GetService("Players")

local Config = require(script.Parent.Config)

local TestTargets = {}

local dummy: Model? = nil

-- A plain R6 dummy with standard joints
local function makeDummy(): Model
	local model = Instance.new("Model")
	model.Name = "Dummy"
	local yellow = Color3.fromRGB(245, 205, 48)
	local brown = Color3.fromRGB(170, 85, 40)
	local gray = Color3.fromRGB(163, 162, 165)
	local dark = Color3.fromRGB(20, 20, 20)

	local function part(name: string, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Massless = true
		p.Parent = model
		return p
	end
	local function joint(name: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = a
		motor.Part1 = b
		motor.C0 = c0
		motor.C1 = c1
		motor.Parent = a
	end

	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), gray)
	root.Transparency = 1
	local torso = part("Torso", Vector3.new(2, 2, 1), brown)
	local head = part("Head", Vector3.new(2, 1, 1), yellow)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	mesh.Parent = head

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

	local function feature(name: string, size: Vector3, x: number, y: number)
		local p = part(name, size, dark)
		joint(name, head, p, CFrame.new(x, y, -0.58) * CFrame.Angles(0, -x * 0.7, 0), CFrame.identity)
	end
	feature("FaceLeft", Vector3.new(0.09, 0.2, 0.06), -0.2, 0.12)
	feature("FaceRight", Vector3.new(0.09, 0.2, 0.06), 0.2, 0.12)
	feature("FaceMouth", Vector3.new(0.4, 0.05, 0.06), 0, -0.22)

	Instance.new("Humanoid").Parent = model
	model.PrimaryPart = root
	return model
end

function TestTargets.get(): { Model }
	local list = {}
	for _, kind in Config.Debug.TestTargets do
		local character = Players.LocalPlayer.Character
		if kind == "Me" and character then
			table.insert(list, character)
		else
			local made = dummy or makeDummy()
			dummy = made
			table.insert(list, made)
		end
	end
	return list
end

return TestTargets
]==])
made.Strokes = make("ModuleScript", "Strokes", package, [==[
--!strict
-- The moment of every key press in HACK, shared by the hands and the click sounds.

local Config = require(script.Parent.Config)

local typing = Config.Typing
local times: { number } = {}
for at = 0.05, typing.FirstAt - 0.1, 0.11 do
	table.insert(times, at) -- fingers already busy before the first word shows
end
for index = 1, #typing.First do
	table.insert(times, typing.FirstAt + (index - 1) * typing.FirstStep)
end
for index = 1, #typing.Second do
	table.insert(times, typing.SecondAt + (index - 1) * typing.SecondStep)
end
table.insert(times, typing.EnterAt)

return times
]==])
made.FrameRate = make("ModuleScript", "FrameRate", package, [==[
--!strict
-- Measures how smoothly the scene ran and prints it in the Output window.

local Config = require(script.Parent.Config)

local FrameRate = {}
FrameRate.__index = FrameRate

local WINDOW = 0.5 -- seconds averaged for "slowest"

function FrameRate.new()
	return setmetatable({ first = nil, windowStart = 0, frames = 0, total = 0, last = 0, slowest = math.huge, slowestAt = 0 }, FrameRate)
end

function FrameRate.frame(self: any, now: number, t: number)
	if not self.first then
		self.first, self.windowStart = now, now
		return
	end
	self.last = now
	self.total += 1
	self.frames += 1
	local length = now - self.windowStart
	if length >= WINDOW then
		local rate = self.frames / length
		if rate < self.slowest then
			self.slowest, self.slowestAt = rate, t
		end
		self.windowStart, self.frames = now, 0
	end
end

function FrameRate.report(self: any, low: boolean)
	if not Config.Debug.ShowReadout or self.total < 30 then
		return
	end
	print(
		string.format(
			"[Override] %s quality: average %d FPS, slowest %d FPS near %.1f seconds",
			if low then "Low" else "High",
			math.round(self.total / (self.last - self.first)),
			math.round(self.slowest),
			self.slowestAt
		)
	)
end

return FrameRate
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

-- Circles the camera past the targets, keeping the one being hit in frame.
local function takeoverKeys(targets: number): { Key }
	local keys = {}
	local first, last = Config.Beats.Takeover, Config.Beats.Charge
	for step = 0, 4 do
		local t = first + (last - first) * step / 4
		-- Half a step after a target is hit, it is the one in the middle of the frame.
		local hit = (t - first) / Config.TakeoverLength * targets - 0.5
		local angle = (hit - (targets - 1) / 2) * Config.Targets.SpacingDegrees
		local around = math.rad(angle - 13.6)
		table.insert(keys, { t, math.sin(around) * 17.5, 3, -math.cos(around) * 17.5, -33 - angle, -4, 50, 0 })
	end
	return keys
end

-- headY is the height of this avatar's head, so tall and short avatars both frame well.
function Shots.build(headY: number, heroWalk: number, targets: number): { Shot }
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
			keys = takeoverKeys(targets),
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
-- Holds the set and the actors: a copy of your avatar and copies of 1 to 5 targets.
-- The real characters never leave their places on the map.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Actor = require(script.Parent.Actor)
local Config = require(script.Parent.Config)

local Stage = {}

local folder: Folder? = nil
local count = Config.Targets.Most

function Stage.origin(): CFrame
	return CFrame.new(Config.SetOrigin)
end

-- How many targets this scene has
function Stage.count(): number
	return count
end

-- When target `index` is taken over. Fewer targets share the same stretch of time.
function Stage.hitTime(index: number): number
	return Config.Beats.Takeover + (index - 1) * Config.TakeoverLength / count
end

-- When target `index` appears in the army
function Stage.arrivalTime(index: number): number
	return Config.ArmyFirst + (index - 1) * Config.ArmyLength / count
end

-- Where target `index` stands at the start, in set space, facing the hero.
function Stage.home(index: number): CFrame
	local angle = math.rad((index - (count + 1) / 2) * Config.Targets.SpacingDegrees)
	local position = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * Config.Targets.Distance
	return CFrame.lookAt(position, Vector3.zero)
end

-- Moves an actor so its feet are at `feet` (set space).
function Stage.place(actor: Actor.Actor, feet: CFrame)
	actor.model:PivotTo(Stage.origin() * feet * CFrame.new(0, actor.height, 0))
end

-- World positions of the hero's right and left hands, for R15 and R6
function Stage.hands(hero: Actor.Actor): (Vector3, Vector3)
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

-- The usable characters in a list, at most Config.Targets.Most of them
function Stage.usable(targets: { Model }): { Model }
	local list = {}
	for _, target in targets do
		if #list < Config.Targets.Most and Actor.usable(target) then
			table.insert(list, target)
		end
	end
	return list
end

-- targets must come from Stage.usable and hold at least one character.
function Stage.open(targets: { Model })
	count = #targets
	local set = folder or Instance.new("Folder")
	set.Name = "OverrideSet"
	folder = set

	local hero = Actor.clone(Players.LocalPlayer.Character :: Model, "Hero")
	local rigs = {}
	for index, target in targets do
		rigs[index] = Actor.rig(target, "Rig" .. index)
	end

	set.Parent = Workspace
	Stage.place(hero, CFrame.identity)
	hero.model.Parent = set
	for index, rig in rigs do
		Stage.place(rig, Stage.home(index))
		rig.model.Parent = set
	end

	return {
		folder = set,
		hero = hero,
		headY = hero.headY,
		rigs = rigs,
		close = function()
			hero.model:Destroy()
			for _, rig in rigs do
				rig.model:Destroy()
			end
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
local edges: { Frame } = {} -- green lines at the top, middle and bottom of the shrinking picture
local glows: { Frame } = {} -- soft light around each of those lines
local spot: Frame -- white point on the middle line
local scraps: { Frame } = {} -- green pieces left on the black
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

		for index = 1, 12 do
			local scrap = fill("Scrap", Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.35, 0.8)), 3)
			scrap.Size = UDim2.fromScale(random:NextNumber(0.02, 0.15), random:NextNumber(0.004, 0.028))
			-- Half above the picture, half below
			local y = if index % 2 == 0 then random:NextNumber(0.03, 0.3) else random:NextNumber(0.7, 0.95)
			scrap.Position = UDim2.fromScale(random:NextNumber(0.05, 0.85), y)
			scrap.Parent = created
			scraps[index] = scrap
		end
		for index = 1, 3 do
			local edge = fill("Edge", if index == 2 then Config.Look.Hot else Config.Look.Green, 4)
			edge.AnchorPoint = Vector2.new(0.5, 0.5)
			edge.Parent = created
			edges[index] = edge
			local glow = fill("EdgeGlow", Config.Look.Green, 4)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			local gradient = Instance.new("UIGradient")
			gradient.Rotation = 90 -- fades up and down
			gradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.35, 0.85),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.65, 0.85),
				NumberSequenceKeypoint.new(1, 1),
			})
			gradient.Parent = glow
			glow.Parent = created
			glows[index] = glow
		end
		spot = fill("Spot", Color3.new(1, 1, 1), 5)
		spot.AnchorPoint = Vector2.new(0.5, 0.5)
		spot.Size = UDim2.fromScale(0.012, 0.03)
		spot.Position = UDim2.fromScale(0.5, 0.5)
		spot.Parent = created

		readout = Instance.new("TextLabel")
		readout.Name = "Readout"
		readout.Position = UDim2.fromOffset(16, 64)
		readout.Size = UDim2.fromOffset(330, 28)
		readout.BackgroundColor3 = Color3.new(0, 0, 0)
		readout.BackgroundTransparency = 0.3
		readout.TextColor3 = Color3.fromRGB(0, 255, 110)
		readout.Font = Enum.Font.Code
		readout.TextSize = 18
		readout.ZIndex = 6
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

-- Like an old TV: the picture is squeezed to a band, then a line, then a point.
local function updateShutoff(t: number)
	local start, finish = Config.Beats.Shutoff, Config.Duration
	local band = Ease.outCubic(Ease.span(t, start, start + 0.07)) * 0.72
	-- Holds for a moment, then snaps shut faster and faster.
	local closed = band + (1 - band) * Ease.inQuad(Ease.span(t, start + 0.12, start + 0.19))
	topBar.Size = UDim2.fromScale(1, closed / 2)
	bottomBar.Size = UDim2.fromScale(1, closed / 2)

	local active = t >= start
	local width = 1 - Ease.inQuad(Ease.span(t, start + 0.2, finish - 0.04))
	local half = (1 - closed) / 2
	for index, edge in edges do
		edge.Visible = active and width > 0
		if edge.Visible then
			local side = index - 2
			edge.Position = UDim2.fromScale(0.5, 0.5 + side * half)
			-- The middle line swells as the picture slams into it.
			local slam = Ease.pulse(t - start - 0.17, 0.02, 0.14)
			edge.Size = UDim2.fromScale(width, if side == 0 then 0.005 + 0.008 * slam else 0.003)
			glows[index].Position = edge.Position
			glows[index].Size = UDim2.fromScale(width, Config.VFX.Shutoff.LineGlow * (if side == 0 then 1 + slam else 0.6))
		end
		glows[index].Visible = edge.Visible
	end
	-- What is left is a bright point that shrinks away.
	local left = 1 - Ease.inQuad(Ease.span(t, start + 0.22, finish - 0.02))
	spot.Visible = active and left > 0
	spot.Size = UDim2.fromScale(0.01 * left, 0.028 * left)
	for index, scrap in scraps do
		scrap.Visible = active and t < start + 0.12 + index * 0.007
	end
end

function Overlay.update(t: number, shotName: string)
	-- Hard cut to black, then a quick reveal.
	black.BackgroundTransparency = Ease.span(t, 0.1, 0.3)

	updateBlocks(t)

	updateShutoff(t)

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
made.TargetScreen = make("ModuleScript", "TargetScreen", package, [==[
--!strict
-- What a target sees while held: Config.TargetMessage typed across a dimmed screen.
-- Everything fades or drifts slowly, so nothing flashes.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)
local Ease = require(script.Parent.Ease)

local TargetScreen = {}

local STEP_NAME = "OverrideTargetScreen"
local FADE = 0.3
local TYPE_TIME = 0.9
local DOT_TIME = 0.45 -- seconds between the dots at the end of the message
local DIM = 0.35 -- how see-through the dark layer is

local gui: ScreenGui? = nil
local shade: Frame
local label: TextLabel
local lines: { Frame } = {}
local scraps: { { frame: Frame, x: number, speed: number } } = {}
local showing = false
local random = Random.new(41)

local function box(name: string, color: Color3, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function build(): ScreenGui
	local green = Config.Look.Green
	local created = Instance.new("ScreenGui")
	created.Name = "OverrideTargetScreen"
	created.ResetOnSpawn = false
	created.DisplayOrder = 1000
	created.ScreenInsets = Enum.ScreenInsets.None

	shade = box("Shade", Color3.fromRGB(0, 8, 4), created)
	shade.Size = UDim2.fromScale(1, 1)
	for index = 1, 16 do
		local scrap = box("Scrap", green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.5, 0.85)), created)
		scrap.Size = UDim2.fromScale(random:NextNumber(0.02, 0.12), random:NextNumber(0.003, 0.014))
		-- Above and below the message, never behind it
		local y = if index % 2 == 0 then random:NextNumber(0.05, 0.36) else random:NextNumber(0.64, 0.95)
		scrap.Position = UDim2.fromScale(0, y)
		scraps[index] = { frame = scrap, x = random:NextNumber(0, 1.2), speed = random:NextNumber(-0.05, 0.05) }
	end
	for index, y in { 0.42, 0.58 } do
		local line = box("Line", green, created)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromScale(0.5, y)
		lines[index] = line
	end

	label = Instance.new("TextLabel")
	label.Name = "Message"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.86, 0.1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Code
	label.TextColor3 = Config.Look.Hot
	label.TextScaled = true -- fits phones as well as big monitors
	label.Text = Config.TargetMessage
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 56
	limit.Parent = label
	label.Parent = created
	return created
end

local function update(age: number)
	local shown = Ease.span(age, 0, FADE)
	shade.BackgroundTransparency = 1 - (1 - DIM) * shown
	for _, line in lines do
		line.Size = UDim2.new(0.8 * Ease.outCubic(shown), 0, 0, 2)
	end
	for _, scrap in scraps do
		scrap.frame.BackgroundTransparency = 1 - 0.7 * shown
		scrap.frame.Position = UDim2.fromScale((scrap.x + age * scrap.speed) % 1.2 - 0.1, scrap.frame.Position.Y.Scale)
	end

	-- Type the message, then keep adding the dots at the end one by one.
	-- Hidden letters still take up room, so the text never shifts.
	local text = Config.TargetMessage
	local length = #text
	local dots = string.match(text, "[%s%.]*$") or ""
	local words = length - #dots
	if age < TYPE_TIME or #dots == 0 then
		label.MaxVisibleGraphemes = math.floor(words * Ease.span(age, 0.1, TYPE_TIME))
	else
		local _, count = string.gsub(dots, "%.", "")
		local lit = math.floor((age - TYPE_TIME) / DOT_TIME) % (count + 1)
		label.MaxVisibleGraphemes = words + math.floor(#dots * lit / math.max(count, 1) + 0.5)
	end
end

function TargetScreen.show()
	if showing then
		return
	end
	showing = true
	local screen = gui or build()
	gui = screen
	update(0)
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local startedAt = os.clock()
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Last.Value, function()
		update(os.clock() - startedAt)
	end)
end

function TargetScreen.hide()
	if not showing then
		return
	end
	showing = false
	RunService:UnbindFromRenderStep(STEP_NAME)
	if gui then
		gui.Parent = nil
	end
end

return TargetScreen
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
local FrameRate = require(script.Parent.FrameRate)
local Overlay = require(script.Parent.Overlay)
local Shots = require(script.Parent.Shots)
local Snapshot = require(script.Parent.Snapshot)
local Stage = require(script.Parent.Stage)

-- Each track has open(ctx), update(ctx, t) and close(). Those with prepare(low)
-- build their parts once, when you join, and reuse them every time.
local tracks: { any } = {
	require(script.Parent.Tracks.World),
	require(script.Parent.Tracks.CodeRain),
	require(script.Parent.Tracks.Motes),
	require(script.Parent.Tracks.Terminals),
	require(script.Parent.Tracks.Traces),
	require(script.Parent.Tracks.Rigs),
	require(script.Parent.Tracks.Collapse),
	require(script.Parent.Tracks.Skull),
	require(script.Parent.Tracks.Explosion),
	require(script.Parent.Tracks.Hero),
	require(script.Parent.Tracks.Sound),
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

-- targets: 1 to 5 characters, R6 or R15. They are copied, never changed.
-- Unusable entries are skipped.
-- Returns false if you have no living character or no target is usable. onEnded always fires exactly once
-- after a true return, and only when everything has been restored.
function Director.play(targets: { Model }, onEnded: (reason: string) -> ()): boolean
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

	local usable = Stage.usable(targets)
	if #usable == 0 then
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
		local ctx: any = Stage.open(usable)
		table.insert(undo, ctx.close)
		ctx.heroWalk = HERO_WALK
		ctx.low = lowQuality()
		for _, track in tracks do
			table.insert(undo, track.close)
			track.open(ctx)
		end
		local shots = Shots.build(ctx.headY, HERO_WALK, #usable)
		local origin = Stage.origin()

		-- The master clock
		local speed = FrameRate.new()
		local startedAt = os.clock()
		local function step()
			local t = Config.Debug.StartAt + (os.clock() - startedAt) * Config.Debug.TimeScale
			if t >= Config.Duration then
				speed:report(ctx.low)
				finish("completed")
				return
			end
			speed:frame(os.clock(), t)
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

	-- The far ring is dimmer, so the near one stands out.
	local far = Config.VFX.Atmosphere.FarRain
	local rings = if low
		then { { lanes = 26, radius = 47, width = 8, columns = 3, glow = 1, copies = 3 }, { lanes = 16, radius = 72, width = 15, columns = 5, glow = far, copies = 2 } }
		else { { lanes = 36, radius = 47, width = 7.5, columns = 4, glow = 1, copies = 3 }, { lanes = 28, radius = 72, width = 13, columns = 6, glow = far, copies = 2 } }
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
made.Motes = make("ModuleScript", "Motes", tracks, [==[
--!strict
-- Tiny specks floating close to the camera, for a sense of depth.
-- They hang still in the room while the camera moves past them.

local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Parent.Config)
local Make = require(script.Parent.Parent.Make)

local Motes = {}

local BOX = 15 -- studs: specks leaving one side of this box come back on the other
local NEAREST = 3

type Mote = { home: Vector3, drift: Vector3, spin: number }

local folder: Folder? = nil
local parts: { BasePart } = {}
local motes: { Mote } = {}
local frames: { CFrame } = {}
local away = CFrame.new(Config.SetOrigin - Vector3.new(0, 40, 0))

function Motes.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Motes"
	folder = created
	local random = Random.new(61)
	for index = 1, if low then 10 else 34 do
		local size = Config.VFX.Atmosphere.Motes * random:NextNumber(0.35, 1)
		local color = Config.Look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.1, 0.65))
		local part = Make.part("Mote", Vector3.new(size * random:NextNumber(1, 2.5), size, size), color, Enum.Material.Neon)
		part.CFrame = away
		part.Parent = created
		parts[index] = part
		motes[index] = {
			home = Vector3.new(random:NextNumber(0, BOX), random:NextNumber(0, BOX), random:NextNumber(0, BOX)),
			drift = Vector3.new(random:NextNumber(-0.3, 0.3), random:NextNumber(-0.7, 0.25), random:NextNumber(-0.3, 0.3)),
			spin = random:NextNumber(-2, 2),
		}
	end
end

function Motes.open(ctx: any)
	Motes.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
end

function Motes.update(ctx: any, t: number)
	local eye = ctx.camera.Position
	local function wrap(home: number, camera: number): number
		return (home - camera) % BOX - BOX / 2
	end
	for index, mote in motes do
		local spot = mote.home + mote.drift * t
		local offset = Vector3.new(wrap(spot.X, eye.X), wrap(spot.Y, eye.Y), wrap(spot.Z, eye.Z))
		frames[index] = if offset.Magnitude < NEAREST then away else CFrame.new(eye + offset) * CFrame.Angles(0, 0, mote.spin * t)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Motes.close() end

return Motes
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
	linkedLine = Draw.text(c, 60, 168, "", 52, hot)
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
	for index = 1, Config.Targets.Most do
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
	linkedLine.Text = string.format("OK   %02d/%02d   LINKED", #ctx.rigs, #ctx.rigs)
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
		row.Visible = index <= Stage.count() and t >= typing.BoundAt + (index - 1) * typing.BoundStep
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
]==])
made.Rigs = make("ModuleScript", "Rigs", tracks, [==[
--!strict
-- The targets: where they are, how they move, and the takeover effect.

local Actor = require(script.Parent.Parent.Actor)
local Config = require(script.Parent.Parent.Config)
local Draw = require(script.Parent.Parent.Draw)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glitch = require(script.Parent.Parent.Glitch)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Pose = require(script.Parent.Parent.Pose)
local Ring = require(script.Parent.Parent.Ring)
local Stage = require(script.Parent.Parent.Stage)

local Rigs = {}

local beats = Config.Beats
local vfx = Config.VFX.Takeover
local BRACKET_GLOW = 1.7
local BODY_GONE = 0.3 -- seconds into COLLAPSE
-- Where the army stands, in studs from the middle, for each number of targets.
-- Small armies skip the middle, because you would hide whoever stands there.
local ARMY_PLACES = { { -4 }, { -4, 8 }, { -8, -4, 8 }, { -8, -4, 4, 8 }, { -8, -4, 0, 4, 8 } }
local ARMY_Z = 2
local SCAN_START, SCAN_END = 0, 0.15 -- seconds after a target is hit
local MOST_LIMBS = 15 -- an R15 body, not counting the head

type Effect = {
	bracket: BillboardGui,
	bracketPart: Part,
	bar: Part,
	trail: BillboardGui, -- soft light above the scan bar
	floor: any,
	pulse: any,
	lamp: Part,
	light: PointLight,
	eyes: any,
	hidden: number, -- how faded the body is now
	flare: any,
	glitch: any,
	shells: { Part }, -- one glowing cover per limb
	stage: number?, -- 0 normal, 1 head converted, 2 fully converted
}

local folder: Folder? = nil
local effects: { Effect } = {}

local function makeBracket(parent: Instance): (Part, BillboardGui)
	local part = Make.part("Bracket", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
	part.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.LightInfluence = 0
	gui.Brightness = BRACKET_GLOW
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
	for index = 1, Config.Targets.Most do
		local part, gui = makeBracket(created)
		local bar = Make.part("ScanBar", Vector3.new(3.9, 0.05, 0.12), Config.Look.Hot, Enum.Material.Neon)
		local trail = Instance.new("BillboardGui")
		trail.LightInfluence = 0
		trail.Brightness = 2
		trail.Size = UDim2.fromScale(3.6, vfx.BarGlow)
		trail.Enabled = false
		local fog = Instance.new("Frame")
		fog.Size = UDim2.fromScale(1, 0.5)
		fog.BackgroundColor3 = Config.Look.Green
		fog.BorderSizePixel = 0
		local fade = Instance.new("UIGradient")
		fade.Rotation = 90
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.6, 0.8),
			NumberSequenceKeypoint.new(1, 0.25),
		})
		fade.Parent = fog
		fog.Parent = trail
		trail.Parent = bar
		local lamp = Make.part("HitLight", Vector3.new(0.05, 0.05, 0.05), Color3.new(0, 0, 0))
		lamp.Transparency = 1
		local light = Instance.new("PointLight")
		light.Color = Config.Look.Green
		light.Brightness = 0
		light.Range = 11
		light.Shadows = false
		light.Parent = lamp
		lamp.Parent = created
		local shells = {}
		for i = 1, MOST_LIMBS do
			shells[i] = Make.part("Shell", Vector3.one, Config.Look.Green, Enum.Material.Neon)
		end
		effects[index] = {
			bracket = gui,
			bracketPart = part,
			bar = bar,
			flare = Flare.new(created),
			glitch = Glitch.new(created, if low then 18 else 64, 2.8, vfx.SliceThickness),
			trail = trail,
			floor = Glow.floor(created, false, not low),
			pulse = Ring.new(created, vfx.PulseSize + 1, Config.Look.Green),
			lamp = lamp,
			light = light,
			eyes = Glow.point(created, true, false),
			hidden = 0,
			shells = shells,
		}
	end
end

function Rigs.open(ctx: any)
	Rigs.prepare(ctx.low);
	(folder :: Folder).Parent = ctx.folder
	for _, effect in effects do
		effect.stage = 0
		effect.hidden = 0
	end
end

-- Where a target stands (set space), or nil while it is out of the scene.
function Rigs.position(index: number, t: number): CFrame?
	local home = Stage.home(index)
	if t >= beats.Army then
		-- They fill in from the right of the picture to the left.
		if t < Stage.arrivalTime(index) then
			return nil
		end
		return CFrame.new(ARMY_PLACES[Stage.count()][index], 0, ARMY_Z)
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
	local angle = gather * math.pi * 1.5 + index * math.pi * 2 / Stage.count()
	local swirl = Vector3.new(math.cos(angle), math.sin(angle), 0) * math.sin(gather * math.pi) * 4
	local target = Config.Skull.Center - Vector3.new(0, 3, 0)
	local across = Ease.mix(lifted, target, gather)
	local height = Ease.mix(lifted.Y, target.Y, Ease.outCubic(collapse))
	return CFrame.new(Vector3.new(across.X, height, across.Z) + swirl) * home.Rotation * CFrame.Angles(0, 0, gather * 6)
end

local function setStage(rig: Actor.Rig, effect: Effect, stage: number)
	local before = effect.stage or 0
	if stage <= before then
		return
	end
	effect.stage = stage
	if before < 1 then
		Actor.blacken(rig.headSkin)
		for _, eye in rig.eyes do
			eye.Transparency = 0
		end
	end
	if stage == 2 then
		Actor.blacken(rig.bodySkin)
		rig.emblem.Enabled = true
	end
end

local function fadeBody(rig: Actor.Rig, effect: Effect, hidden: number)
	local step = math.floor(hidden * 10 + 0.5) / 10
	if step ~= effect.hidden then
		effect.hidden = step
		for _, part in rig.parts do
			part.LocalTransparencyModifier = step
		end
		rig.emblem.Enabled = step < 0.5 and effect.stage == 2
	end
end

local function hideEffects(effect: Effect)
	effect.glitch:hide()
	effect.flare:hide()
	effect.floor:hide()
	effect.pulse:hide()
	effect.eyes:hide()
	effect.bracket.Enabled = false
	effect.trail.Enabled = false
	effect.light.Brightness = 0
end

local function updateRig(rig: Actor.Rig, effect: Effect, index: number, t: number)
	local origin = Stage.origin()
	local feet = Rigs.position(index, t)
	-- In COLLAPSE the body gives way to flying slices.
	local tearing = t >= beats.Collapse and t < beats.SkullForms
	Stage.show(rig.model, feet ~= nil and not (tearing and t >= beats.Collapse + BODY_GONE + 0.05))
	if not feet then
		hideEffects(effect)
		rig.outline.Enabled = false
		return
	end

	local age = t - Stage.hitTime(index)
	local arrival = if t >= beats.Army then t - Stage.arrivalTime(index) else math.huge
	-- 1 at the moment of a hit or arrival, falling to 0.
	local shock = if age >= 0 then math.max(1 - age / 0.42, 0) else 0
	shock = math.max(shock, 1 - arrival / 0.4, 0)

	-- Jerk: arms thrown out, head back, body shoved sideways
	local floating = Ease.span(t, beats.Pull, beats.Pull + 0.4) * (if t < beats.Army then 1 else 0)
	local kick = math.sin(math.min(shock, 1) * math.pi * 0.5)
	local relaxed = if age > 0.4 then 14 else 0
	local out = relaxed + kick * 62 + floating * 45
	local sway = if t >= beats.Army then math.sin(t * 1.8 + index) * 2 else math.sin(t * 7 + index * 2) * 9 * floating
	Pose.apply(rig.joints, {
		rightArm = sway,
		leftArm = -sway,
		rightOut = out,
		leftOut = out,
		rightElbow = 6 + kick * 40,
		leftElbow = 6 + kick * 25,
		rightKnee = -floating * 24,
		legsOut = 3 + kick * 8 + floating * 14,
		nod = kick * 24 - floating * 18,
	})
	local shove = CFrame.identity
	if shock > 0 then
		local jolt = math.noise(t * 17, index * 3.1) * shock
		shove = CFrame.new(jolt * 0.9, 0, 0) * CFrame.Angles(kick * -0.12, 0, jolt * 0.25)
	end
	Stage.place(rig, feet * shove)

	-- Scan bar sweeps from head to feet; everything above it has been converted.
	fadeBody(rig, effect, if tearing then Ease.inOut(Ease.span(t, beats.Collapse + 0.04, beats.Collapse + BODY_GONE)) else 0)
	local scan = Ease.inOut(Ease.span(age, SCAN_START, SCAN_END))
	local scanning = scan > 0 and scan < 1
	local tall = rig.scale
	local middle = origin * feet * CFrame.new(0, 2.6 * tall, 0)
	local barY = (5.3 - scan * 5.4) * tall
	Stage.show(effect.bar, scanning)
	effect.trail.Enabled = scanning
	if scanning then
		effect.bar.CFrame = origin * feet * CFrame.new(0, barY, -0.75)
		effect.flare:set(effect.bar.Position, 12, 0.4)
	else
		effect.flare:hide()
	end
	setStage(rig, effect, if scan >= 1 then 2 elseif scan > 0.18 then 1 else 0)
	-- A see-through green body follows the bar down, then melts away.
	local melt = Ease.span(age, SCAN_END, SCAN_END + vfx.BodyFade)
	local covering = age > 0 and melt < 1
	local clear = vfx.BodyClear + (1 - vfx.BodyClear) * Ease.outCubic(melt)
	for limb, shell in effect.shells do
		local body = if covering then rig.limbs[limb] else nil
		if not body then
			Stage.show(shell, false)
			continue
		end
		local size = body.Size
		local top = body.Position.Y - origin.Position.Y + size.Y / 2 - feet.Position.Y
		local covered = math.clamp((top - barY) / size.Y, 0, 1)
		local shown = covered > 0.02
		Stage.show(shell, shown)
		if shown then
			shell.Size = Vector3.new(size.X + 0.05, size.Y * covered, size.Z + 0.05)
			shell.CFrame = body.CFrame * CFrame.new(0, size.Y * (1 - covered) / 2, 0)
			Make.fade(shell, clear)
		end
	end

	-- Outline: white-hot as the body is taken or arrives, then a thin steady green
	local heat = math.max(1 - math.max(age - SCAN_END, 0) / 0.4, 1 - arrival / 0.5, 0) ^ 2
	local arriving = Ease.outCubic(Ease.span(arrival, 0, Config.VFX.Army.ArriveFade))
	rig.outline.Enabled = scan >= 1
	rig.outline.OutlineColor = Config.Look.Green:Lerp(Config.Look.Hot, heat)
	rig.outline.OutlineTransparency = effect.hidden
	rig.outline.FillTransparency = if arrival < math.huge then 0.1 + 0.9 * arriving else 1

	-- Each hit lights the body and the floor, and sends out a ring.
	local ground = feet.Position * Vector3.new(1, 0, 1)
	local since = if t >= beats.Army then arrival else age
	local hit = Ease.pulse(since, 0.05, 0.5)
	local steady = if t >= beats.Army then 0.85 * arriving elseif scan >= 1 then 0.3 * (1 - Ease.span(t, beats.Collapse, beats.Collapse + 0.4)) else 0
	effect.light.Brightness = vfx.HitLight * hit
	effect.lamp.CFrame = origin * feet * CFrame.new(0, 3 * tall, -2.5)
	local spread = if t >= beats.Army then Config.VFX.Army.FloorGlow else vfx.FloorGlow
	effect.floor:set(origin * (ground + Vector3.new(0, 0.14, 0)), spread * (0.8 + 0.4 * hit), math.max(hit, steady))
	local run = Ease.outCubic(Ease.span(since, 0, 0.5))
	effect.pulse:set(ground + Vector3.new(0, 0.18, 0), vfx.PulseSize * run, 0.05 + 0.22 * (1 - run), if since > 0 then (1 - run) ^ 0.7 else 0)

	-- Eyes glow brightest in the army, and swell gently one after another.
	local eye = (rig.eyes[1].Position + rig.eyes[2].Position) / 2
	local toward = feet.LookVector * 0.35
	local breathe = 0.85 + 0.15 * math.sin(t * 3 + index * 1.4)
	local stare = if t >= beats.Army then arriving * breathe elseif scan >= 1 then 0.45 * (1 - effect.hidden) else 0
	effect.eyes:set(eye + toward, Config.VFX.Army.EyeGlow * tall * 1.5, stare * 0.5, Config.VFX.Army.EyeGlow * tall * 0.8)

	effect.glitch:draw(middle, Vector3.new(6, 5.4 * tall, 2.2), if tearing then 0.5 else math.min(shock * 1.1, 1), t + index * 0.013)

	-- Targeting bracket snaps down onto the target, holds, and vanishes
	local framed = since > -0.12 and since < 0.4
	effect.bracket.Enabled = framed
	if framed then
		local zoom = 1 + 0.8 * (1 - Ease.outCubic(Ease.span(since, -0.12, 0.06)))
		effect.bracketPart.CFrame = middle
		-- It fades by opening up again, instead of just switching off.
		zoom += 0.25 * Ease.inQuad(Ease.span(since, 0.25, 0.4))
		effect.bracket.Brightness = BRACKET_GLOW * Ease.span(since, -0.12, -0.02) * (1 - Ease.span(since, 0.24, 0.4))
		effect.bracket.Size = UDim2.fromScale(5.4 * zoom * tall, 6.7 * zoom * tall)
	end
end

function Rigs.update(ctx: any, t: number)
	for index, rig in ctx.rigs do
		updateRig(rig, effects[index], index, t)
	end
end

function Rigs.close()
	for _, effect in effects do
		hideEffects(effect)
		effect.bar.Parent = nil
		for _, shell in effect.shells do
			shell.Parent = nil
		end
	end
end

return Rigs
]==])
made.Collapse = make("ModuleScript", "Collapse", tracks, [==[
--!strict
-- COLLAPSE and SKULL FORMS: the bodies come apart into thin slices, crossed by
-- long light streaks and glowing points joined by jagged lines. It all spirals to
-- one point, then weaves across the edge where the skull is being built.

local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Collapse = {}

local beats = Config.Beats
local vfx = Config.VFX.Collapse
local POINTS = 6
-- Half the body's width at heights from the feet (0) to the top of the head (1)
local BODY = { 1, 1, 1, 1.9, 2, 1.9, 0.65 }
type Slice = { owner: number, share: number, drift: Vector3, born: number, home: number }
type Streak = { spread: Vector3, weave: Vector3, tilt: number, spin: number, born: number }

local folder: Folder? = nil
local parts: { BasePart } = {}
local streaks: { Streak } = {}
local frames: { CFrame } = {}
local glints: { any } = {}
local links: { any } = {}
local sliceParts: { BasePart } = {}
local slices: { Slice } = {}
local sliceFrames: { CFrame } = {}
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
	for index = 1, if low then 26 else 66 do
		local color = if random:NextNumber() < 0.33 then look.Hot else look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.5))
		local part = Make.part("Streak", Vector3.new(random:NextNumber(vfx.StreakShortest, vfx.StreakLongest), random:NextNumber(0.03, 0.09), 0.04), color, Enum.Material.Neon)
		part.CFrame = away
		part.Parent = created
		parts[index] = part
		streaks[index] = {
			spread = Vector3.new(random:NextNumber(-3.5, 3.5), random:NextNumber(-3.5, 5.5), random:NextNumber(-2, 2)),
			weave = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-3.5, 2), random:NextNumber(0, 3)),
			tilt = math.rad(random:NextNumber(-20, 20)),
			spin = random:NextNumber(-1.1, 1.1),
			born = beats.Collapse + random:NextNumber(0.02, 0.4),
		}
	end
	for index = 1, POINTS do
		glints[index] = Glow.point(created, true, false)
		if index > 1 then
			links[index - 1] = Bolt.new(created, 5, 0.15, look.Hot, 0.1)
		end
	end
	local each = if low then 10 else 26
	for owner = 1, Config.Targets.Most do
		for step = 1, each do
			local share = (step - 0.5) / each
			local half = BODY[math.clamp(math.ceil(share * #BODY), 1, #BODY)]
			local color = if random:NextNumber() < 0.15 then look.Hot else look.Green:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.6))
			local width = half * random:NextNumber(0.7, 1.9)
			local part = Make.part("Slice", Vector3.new(width, random:NextNumber(0.05, 0.14), 0.7), color, Enum.Material.Neon)
			part.CFrame = away
			part.Parent = created
			table.insert(sliceParts, part)
			table.insert(slices, {
				owner = owner,
				share = share,
				home = random:NextNumber(-0.4, 0.4) * half,
				drift = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.15, 0.15), random:NextNumber(-0.3, 0.3)) * vfx.SliceSpread,
				born = beats.Collapse + (1 - share) * 0.18 + random:NextNumber(0, 0.06), -- from the head down
			})
		end
	end
end

function Collapse.open(ctx: any)
	Collapse.prepare(ctx.low)
end

local function hide()
	for _, set in { glints, links } do
		for _, item in set do
			item:hide()
		end
	end
end

local function updateSlices(t: number)
	local origin = Stage.origin()
	local gather = Ease.span(t, beats.Collapse, beats.SkullForms)
	local gone = Ease.span(t, beats.SkullForms - 0.12, beats.SkullForms + 0.12)
	local feet: { any } = {}
	for index = 1, Stage.count() do
		feet[index] = Rigs.position(index, math.min(t, beats.SkullForms - 0.001))
	end
	for index, slice in slices do
		local base = feet[slice.owner]
		local age = t - slice.born
		if not base or age < 0 or gone >= 1 then
			sliceFrames[index] = away
			continue
		end
		-- Drift apart, jumping in small steps, then close up again as they spiral in
		local apart = Ease.outCubic(math.min(age / 0.45, 1)) * (1 - 0.75 * Ease.inQuad(gather))
		local jump = math.noise(index * 0.71, math.floor(t * 14) * 0.37 + 0.2) * 0.9 * apart
		local tall = 6.4 * (1 - 0.55 * Ease.inQuad(gather))
		local offset = Vector3.new(slice.home + jump, slice.share * tall, 0) + slice.drift * apart
		sliceFrames[index] = origin * CFrame.new(base.Position + offset)
		Make.fade(sliceParts[index], math.max(1 - Ease.outCubic(math.min(age / 0.1, 1)), Ease.inQuad(gone)))
	end
	Workspace:BulkMoveTo(sliceParts, sliceFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

function Collapse.update(_ctx: any, t: number)
	local done = beats.SkullAwakens
	local active = t >= beats.Collapse and t < done
	Stage.show(folder :: Folder, active)
	if not active then
		hide()
		return
	end
	updateSlices(t)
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
		local feet = Rigs.position((index - 1) % Stage.count() + 1, math.min(t, beats.SkullForms - 0.001))
		local position = edge
		if feet then
			position = feet.Position + Vector3.new(0, 2.6, 0) + streak.spread * (1.25 - gather * 0.7)
		end
		local angle = t * 3 * streak.spin
		local weave = Vector3.new(streak.weave.X * math.cos(angle), streak.weave.Y, streak.weave.Z)
		position = Ease.mix(position, edge + weave, blend)
		if leaving > 0 then
			position += Vector3.new(math.sign(streak.weave.X) * Ease.inQuad(leaving) * 45, 0, 0)
		end
		local risen = Ease.outCubic(math.min((t - streak.born) / 0.14, 1))
		Make.fade(parts[index], math.max(1 - risen, leaving))
		frames[index] = origin * CFrame.new(position) * CFrame.Angles(0, streak.spin * 0.3, streak.tilt + streak.spin * gather * 0.8)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

	local spots: { Vector3 } = {}
	local rise = Ease.outCubic(Ease.span(t, beats.Collapse + 0.1, beats.Collapse + 0.35)) * (1 - leaving) ^ 2
	for index, glint in glints do
		local angle = t * 4 + index * 1.05
		local around = Vector3.new(math.cos(angle) * 8, math.sin(angle * 1.7) * 2 - 1, 1.5)
		local position = edge + around
		if blend < 1 then
			local feet = Rigs.position((index - 1) % Stage.count() + 1, math.min(t, beats.SkullForms - 0.001))
			if feet then
				position = Ease.mix(feet.Position + Vector3.new(math.sin(angle) * 2.5, 3.5 + 3 * math.sin(index * 2.4 + t * 2), 1.5), position, blend)
			end
		end
		spots[index] = position
		-- Every point pulses at its own pace.
		local pulse = 0.8 + 0.2 * math.sin(t * (7 + index) + index * 2)
		glint:set(origin * position, vfx.PointSize * pulse, rise * pulse)
	end
	for index, link in links do
		link:draw({
			from = spots[index],
			to = spots[index + 1],
			rise = 0,
			reach = rise,
			jitter = 0.7,
			seed = index + 120,
			thickness = rise * (0.75 + 0.5 * math.noise(t * 10, index * 4.1)),
		}, t)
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
]==])
made.Explosion = make("ModuleScript", "Explosion", tracks, [==[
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
]==])
made.Hero = make("ModuleScript", "Hero", tracks, [==[
--!strict
-- Your avatar's copy: typing, crouching, throwing, snapping, walking and posing.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Pose = require(script.Parent.Parent.Pose)
local Stage = require(script.Parent.Parent.Stage)
local Strokes = require(script.Parent.Parent.Strokes)

local Hero = {}

local beats = Config.Beats
local STEPS_PER_SECOND = 2.1

local STAND: Pose.Angles = { rightArm = 4, rightOut = 16, rightElbow = 16, leftArm = 4, leftOut = 16, leftElbow = 16, legsOut = 5 }
local TYPE: Pose.Angles = { rightArm = 27, rightOut = 2, rightElbow = 62, leftArm = 27, leftOut = 2, leftElbow = 62, nod = -12, lean = 4, legsOut = 5 }
local ENTER_UP: Pose.Angles = { rightArm = 44, rightOut = 8, rightElbow = 66, leftArm = 27, leftOut = 2, leftElbow = 62, nod = -8, lean = 2, legsOut = 5 }
local ENTER_DOWN: Pose.Angles = { rightArm = 25, rightOut = 8, rightElbow = 56, leftArm = 27, leftOut = 2, leftElbow = 62, nod = -14, lean = 7, legsOut = 5 }
local CROUCH: Pose.Angles = { rightArm = 18, rightOut = 32, rightElbow = 55, leftArm = 18, leftOut = 32, leftElbow = 55, leftLeg = 78, leftKnee = -88, rightLeg = -12, rightKnee = -75, legsOut = 8, lean = 26, nod = 10 }
local GATHER: Pose.Angles = { rightArm = -22, rightOut = 26, rightElbow = 70, leftArm = 24, leftOut = 30, leftElbow = 62, leftLeg = 84, leftKnee = -96, rightLeg = -14, rightKnee = -80, legsOut = 8, lean = 32, twist = -16, nod = 16 }
local THROW: Pose.Angles = { rightArm = 98, rightOut = 10, rightElbow = 4, leftArm = -24, leftOut = 30, leftElbow = 36, leftLeg = 42, leftKnee = -46, rightLeg = -28, rightKnee = -14, lean = 14, twist = 20, nod = 8 }
local LIFT: Pose.Angles = { rightArm = 122, rightOut = 12, rightElbow = 12, leftArm = -10, leftOut = 26, leftElbow = 40, leftLeg = 24, leftKnee = -28, rightLeg = -18, rightKnee = -8, lean = 2, twist = 14, nod = 14 }
local RAISE: Pose.Angles = { rightArm = 138, rightOut = 26, rightElbow = 22, leftArm = 6, leftOut = 22, leftElbow = 30, legsOut = 9, nod = 12 }
local SNAP_LOW: Pose.Angles = { rightArm = 30, rightOut = 20, rightElbow = 70, leftArm = 22, leftOut = 14, leftElbow = 66, legsOut = 5 }
local SNAP_READY: Pose.Angles = { rightArm = 58, rightOut = 30, rightElbow = 84, leftArm = 24, leftOut = 14, leftElbow = 72, legsOut = 5, tilt = -4, nod = 3 }
local SNAP: Pose.Angles = { rightArm = 50, rightOut = 32, rightElbow = 74, leftArm = 24, leftOut = 14, leftElbow = 72, legsOut = 5, tilt = -5, nod = 5 }
local POSE_LOW: Pose.Angles = { rightArm = 34, rightOut = 34, rightElbow = 80, leftArm = 8, leftOut = 22, leftElbow = 38, legsOut = 8, nod = -4 }
local POSE: Pose.Angles = { rightArm = 58, rightOut = 48, rightElbow = 100, leftArm = 8, leftOut = 24, leftElbow = 42, legsOut = 9, tilt = 7, nod = 3 }

-- Each move blends from whatever came before into its pose between two times.
type Move = { from: number, to: number, pose: Pose.Angles }
local function cut(at: number, pose: Pose.Angles): Move
	return { from = at - 0.01, to = at, pose = pose }
end
local enter = Config.Typing.EnterAt
local MOVES: { Move } = {
	{ from = enter - 0.2, to = enter - 0.08, pose = ENTER_UP },
	{ from = enter - 0.06, to = enter, pose = ENTER_DOWN },
	cut(beats.Traces, STAND),
	cut(beats.Charge, CROUCH),
	{ from = beats.Charge + 0.08, to = beats.Pull - 0.02, pose = GATHER },
	{ from = beats.Pull, to = beats.Pull + 0.12, pose = THROW },
	{ from = beats.Pull + 0.3, to = beats.Collapse - 0.1, pose = LIFT },
	cut(beats.Collapse, RAISE),
	cut(beats.Snap, SNAP_LOW),
	{ from = beats.Snap, to = beats.Snap + 0.24, pose = SNAP_READY },
	{ from = Config.SnapAt - 0.03, to = Config.SnapAt + 0.02, pose = SNAP },
	cut(beats.Explosion, STAND),
	cut(beats.Pose, POSE_LOW),
	{ from = beats.Pose, to = beats.Pose + 0.16, pose = POSE },
}

local flare: any = nil
local star: any = nil
local grinning = false

function Hero.prepare(_low: boolean) end

function Hero.open(ctx: any)
	-- Inside the copy, so they are cleaned up with it
	flare = Flare.new(ctx.hero.model)
	star = Flare.new(ctx.hero.model, true)
	grinning = false
end

-- Dynamic heads can smile by themselves. Classic heads need a face picture.
local function grin(model: Model)
	local head = model:FindFirstChild("Head")
	if not head then
		return
	end
	local controls = head:FindFirstChildOfClass("FaceControls")
	if controls then
		for property, value in
			{
				LeftLipCornerPuller = 1,
				RightLipCornerPuller = 1,
				LeftCheekRaiser = 0.6,
				RightCheekRaiser = 0.6,
				JawDrop = 0.35,
			} :: { [string]: number }
		do
			(controls :: any)[property] = value
		end
	end
	local face = head:FindFirstChildOfClass("Decal")
	if face and Config.Images.GrinFace ~= "" then
		face.Texture = Config.Images.GrinFace
	end
end

function Hero.update(ctx: any, t: number)
	local pose = TYPE
	for _, move in MOVES do
		if t >= move.from then
			pose = Pose.mix(pose, move.pose, Ease.inOut(Ease.span(t, move.from, move.to)))
		end
	end
	local live = Pose.mix(pose, pose, 0) :: any

	if t < enter - 0.2 then
		-- Hands take turns tapping
		for index, at in Strokes do
			local age = t - at
			if age > -0.05 and age < 0.06 then
				local side = if index % 2 == 0 then "leftElbow" else "rightElbow"
				live[side] += 9 * math.abs(age) / 0.06 - 5
			end
		end
	elseif t >= beats.Army and t < beats.Pose then
		local phase = (t - beats.Army) * STEPS_PER_SECOND * math.pi
		local swing = math.sin(phase)
		live.rightLeg += 26 * swing
		live.leftLeg -= 26 * swing
		live.rightKnee -= 34 * math.max(math.cos(phase), 0)
		live.leftKnee -= 34 * math.max(-math.cos(phase), 0)
		live.rightArm -= 20 * swing
		live.leftArm += 20 * swing
		live.twist -= 5 * swing
	else
		live.nod += math.sin(t * 2.2) * 1.2 -- breathing
	end
	Pose.apply(ctx.hero.joints, live)

	local walk = ctx.heroWalk * Ease.span(t, beats.Army, beats.Pose)
	Stage.place(ctx.hero, CFrame.new(0, 0, walk))

	if t >= beats.Snap and not grinning then
		grinning = true
		grin(ctx.hero.model)
	end

	-- The snap: a star at the fingers and a thin line right across the picture
	local age = t - Config.SnapAt
	if age >= 0 and t < beats.Explosion then
		local right = Stage.hands(ctx.hero)
		flare:set(right, 16, 0.16 + 0.3 * math.exp(-age * 18))
		star:set(right, 1.3 + 2.4 * math.exp(-age * 14), 1.3 + 2.4 * math.exp(-age * 14))
	else
		flare:hide()
		star:hide()
	end
end

function Hero.close()
	if flare then
		flare:hide()
		star:hide()
	end
end

return Hero
]==])
made.Sound = make("ModuleScript", "Sound", tracks, [==[
--!strict
-- Plays Config.Sounds at the times in Config.Cues. Blank IDs are skipped.

local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Strokes = require(script.Parent.Parent.Strokes)

local SoundTrack = {}

local LATE = 0.2 -- a cue missed by more than this is skipped, e.g. when StartAt jumps ahead
local CLICK_VOICES = 4

type Cue = { time: number, sound: Sound, volume: number }

local folder: Folder? = nil
local cues: { Cue } = {}
local hum: Sound? = nil
local nextCue = 1

function SoundTrack.prepare(_low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "OverrideSounds"
	folder = created

	local function make(name: string): Sound?
		local id = (Config.Sounds :: any)[name]
		if not id or id == "" then
			return nil
		end
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = id
		sound.Parent = created
		return sound
	end

	hum = make("Hum")
	if hum then
		hum.Looped = true
	end
	for _, cue in Config.Cues do
		local sound = make(cue.Sound)
		if sound then
			table.insert(cues, { time = cue.Time, sound = sound, volume = cue.Volume })
		end
	end
	-- A few copies take turns, so fast clicks do not cut each other off.
	local voices: { Sound } = {}
	for index = 1, CLICK_VOICES do
		voices[index] = make("KeyClick") :: Sound
	end
	if #voices > 0 then
		for index, at in Strokes do
			local volume = if index == #Strokes then 1 else 0.5
			table.insert(cues, { time = at, sound = voices[index % #voices + 1], volume = volume })
		end
	end
	table.sort(cues, function(a, b)
		return a.time < b.time
	end)

	local all = created:GetChildren()
	if #all > 0 then
		task.spawn(function()
			ContentProvider:PreloadAsync(all)
		end)
	end
end

function SoundTrack.open(ctx: any)
	SoundTrack.prepare(ctx.low);
	(folder :: Folder).Parent = SoundService
	nextCue = 1
	if hum then
		hum.Volume = 0
		hum:Play()
	end
end

function SoundTrack.update(_ctx: any, t: number)
	while cues[nextCue] and t >= cues[nextCue].time do
		local cue = cues[nextCue]
		nextCue += 1
		if t - cue.time < LATE then
			cue.sound.Volume = cue.volume
			cue.sound.TimePosition = 0
			cue.sound:Play()
		end
	end
	if hum then
		local off = Config.Beats.Shutoff
		hum.Volume = Config.HumVolume * Ease.span(t, 0, 0.3) * (1 - Ease.span(t, off, off + 0.2))
	end
end

function SoundTrack.close()
	if hum then
		hum:Stop()
	end
	for _, cue in cues do
		cue.sound:Stop()
	end
	if folder then
		folder.Parent = nil
	end
end

return SoundTrack
]==])
made.Tendrils = make("ModuleScript", "Tendrils", tracks, [==[
--!strict
-- CHARGE and PULL: glowing hands, then crackling tendrils that arc from the
-- hero's hand to the targets, each trailing a line down to the floor.

local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glow = require(script.Parent.Parent.Glow)
local Make = require(script.Parent.Parent.Make)
local Rigs = require(script.Parent.Rigs)
local Stage = require(script.Parent.Parent.Stage)

local Tendrils = {}

local beats = Config.Beats
local vfx = Config.VFX.Tendrils
-- Different heights and side swings, so they fan out and never look copied
local RISE = { 4.6, 1.4, 3, 6, 2 }
local BOW = { -4, 2, 0, -1.5, 4.5 }

type Tendril = { core: any, crackle: any, halo: any?, leash: any }

local folder: Folder? = nil
local tendrils: { Tendril } = {}
local palms: { any } = {}
local lamp: Part
local lampLight: PointLight
local handGlows: { any } = {}
local footGlow: any
local footSpot: any

function Tendrils.prepare(low: boolean)
	if folder then
		return
	end
	local created = Instance.new("Folder")
	created.Name = "Tendrils"
	folder = created
	local look = Config.Look
	local segments = if low then 8 else 14
	for index = 1, Config.Targets.Most do
		tendrils[index] = {
			core = Bolt.new(created, segments, vfx.CoreWidth, look.Hot, 0),
			crackle = Bolt.new(created, segments, 0.04, look.Green, 0.15, not low),
			halo = if low then nil else Bolt.new(created, segments, vfx.GlowWidth, look.Green, 0.72),
			leash = Bolt.new(created, 3, 0.09, look.Green, 0.1),
		}
	end
	handGlows = { Glow.point(created, true, not low), Glow.point(created, true, not low) }
	footGlow = Glow.floor(created, false, not low)
	footSpot = Glow.point(created, true, not low)
	palms = { Flare.new(created), Flare.new(created) }
	lamp = Make.part("PalmLight", Vector3.new(0.05, 0.05, 0.05), look.Green)
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = look.KeyLight
	glow.Brightness = 3
	glow.Range = 9
	glow.Shadows = false
	glow.Parent = lamp
	lampLight = glow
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
	for _, item in { palms[1], palms[2], handGlows[1], handGlows[2], footGlow, footSpot } do
		item:hide()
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

	local origin = Stage.origin()
	-- Hands: build up through CHARGE, flash on the throw, then settle
	local right, left = Stage.hands(ctx.hero)
	local charge = Ease.inOut(Ease.span(t, beats.Charge, beats.Pull))
	local throw = Ease.pulse(t - beats.Pull + 0.03, 0.06, 0.45)
	local fade = (1 - Ease.span(t, beats.Collapse, gone)) ^ 2
	local flicker = 1 - vfx.Flicker * (0.5 + math.noise(t * 11, 4.2))
	local size = (if t < beats.Pull then charge else 0.5 + throw) * fade * flicker
	local other = if t < beats.Pull then size else throw * 0.5
	palms[1]:set(right, 5 * size, 0.45 * size)
	palms[2]:set(left, 4 * other, 0.35 * other)
	handGlows[1]:set(right, vfx.HandGlow * (0.5 + 0.5 * size), size)
	handGlows[2]:set(left, vfx.HandGlow * 0.8 * (0.5 + 0.5 * other), other)
	lampLight.Brightness = 1 + 2.2 * size

	-- Power pools under the hero's feet and runs out along the lines.
	local pool = math.min(0.35 + 0.65 * charge, 1) * Ease.span(t, beats.Charge, beats.Charge + 0.12) * fade
	footGlow:set(origin * Vector3.new(0, 0.15, -0.8), vfx.FootGlow * (0.8 + 0.2 * charge + 0.25 * throw), pool * 0.9)
	footSpot:set(origin * Vector3.new(0, 0.35, -2.2), 4.5 * (1 + throw * 0.5), pool * flicker)
	lamp.CFrame = CFrame.new(right)

	local hand = right - Config.SetOrigin
	for index, tendril in tendrils do
		local rig = ctx.rigs[index]
		local feet = rig and Rigs.position(index, t)
		if feet then
			local chest = feet.Position + Vector3.new(0, 3.2 * rig.scale, 0)
			local leave = beats.Pull + 0.03 + index * 0.02
			local reach = Ease.outCubic(Ease.span(t, leave, leave + 0.3))
			-- Each one flickers on its own, and is thickest as it leaps out.
			local own = 1 - vfx.Flicker * (0.5 + math.noise(t * 9, index * 5.7))
			local power = own * fade * (1 + 0.7 * throw)
			local shape: any = {
				from = hand,
				to = chest,
				rise = RISE[(index - 1) % #RISE + 1],
				reach = reach,
				bow = BOW[(index - 1) % #BOW + 1],
				jitter = vfx.Crackle,
				flow = vfx.Waves,
				seed = index,
				thickness = power,
			}
			tendril.core:draw(shape, t)
			if tendril.halo then
				tendril.halo:draw(shape, t)
			end
			-- The crackle clings to the same path, a little looser and covered in spikes.
			shape.jitter = vfx.Crackle * 2.2
			shape.spike = vfx.Spikes
			tendril.crackle:draw(shape, t)

			local home = Stage.home(index).Position
			tendril.leash:draw({
				from = home,
				to = feet.Position + Vector3.new(0, 0.6, 0),
				rise = 0,
				reach = Ease.span(feet.Position.Y, 0.1, 0.8),
				jitter = 0.08,
				seed = index + 40,
				thickness = own * fade,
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
-- Decides who may activate and who gets hit, holds everyone still, kills the
-- targets at the explosion, and always lets everyone else go again.
-- It creates no visuals, and it never trusts a client about any of this.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any

local GRACE = 3 -- extra seconds before the server releases a player whose client went quiet

local activate = Instance.new("RemoteFunction")
activate.Name = "Activate"
local finished = Instance.new("RemoteEvent")
finished.Name = "Finished"
local targeted = Instance.new("RemoteEvent") -- tells a target to show or clear the message
targeted.Name = "Targeted"

type Body = { player: Player, character: Model, humanoid: Humanoid, root: BasePart }

local readyAt: { [Player]: number } = {}
local holds: { [Player]: () -> () } = {} -- everyone being held: activators and targets
local scenes: { [Player]: { Body } } = {} -- activator -> targets still waiting to die

-- The player's living body, or nil if there is nothing usable right now.
local function bodyOf(player: Player): Body?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or not root or not root:IsA("BasePart") then
		return nil
	end
	-- Holding a seated player would freeze the whole vehicle.
	if humanoid.Health <= 0 or humanoid.SeatPart then
		return nil
	end
	return { player = player, character = character, humanoid = humanoid, root = root }
end

local function release(player: Player)
	local undo = holds[player]
	if undo then
		holds[player] = nil
		undo()
	end
end

local function isTarget(player: Player): boolean
	for _, targets in scenes do
		for _, body in targets do
			if body.player == player then
				return true
			end
		end
	end
	return false
end

-- Ends the activator's part. Targets who are still waiting to die are spared.
local function endScene(player: Player)
	local targets = scenes[player]
	if targets then
		scenes[player] = nil
		for _, body in targets do
			release(body.player)
		end
	end
	release(player)
end

local function hold(body: Body, asTarget: boolean)
	local player, humanoid, root = body.player, body.humanoid, body.root
	local wasAnchored = root.Anchored
	root.Anchored = true

	local connections = {
		humanoid.Died:Connect(function()
			endScene(player)
		end),
	}
	if asTarget then
		targeted:FireClient(player, true)
		humanoid:UnequipTools()
		table.insert(
			connections,
			body.character.ChildAdded:Connect(function(item)
				if item:IsA("Tool") then
					task.defer(function()
						humanoid:UnequipTools()
					end)
				end
			end)
		)
	end

	local function undo()
		for _, connection in connections do
			connection:Disconnect()
		end
		if asTarget then
			targeted:FireClient(player, false)
		end
		if root.Parent then
			root.Anchored = wasAnchored
			if not wasAnchored then
				pcall(function()
					root:SetNetworkOwner(player)
				end)
			end
		end
	end
	holds[player] = undo

	task.delay(Config.Duration / Config.Debug.TimeScale + GRACE, function()
		if holds[player] == undo then
			release(player)
		end
	end)
end

-- The nearest living players in front of the activator
local function findTargets(from: Body): { Body }
	local rules = Config.Targeting
	local view = from.root.CFrame
	local ahead = view.LookVector * Vector3.new(1, 0, 1)
	local narrowest = math.cos(math.rad(rules.Angle / 2))
	local found: { { body: Body, distance: number } } = {}
	for _, player in Players:GetPlayers() do
		local body = if player ~= from.player and not holds[player] then bodyOf(player) else nil
		-- A ForceField means the player has only just spawned.
		if body and not body.character:FindFirstChildOfClass("ForceField") then
			local offset = body.root.Position - view.Position
			local flat = offset * Vector3.new(1, 0, 1)
			local inFront = flat.Magnitude < 1
				or ahead.Magnitude < 0.01
				or flat.Unit:Dot(ahead.Unit) >= narrowest
			if inFront and offset.Magnitude <= rules.Range then
				table.insert(found, { body = body, distance = offset.Magnitude })
			end
		end
	end
	table.sort(found, function(a, b)
		return a.distance < b.distance
	end)
	local targets = {}
	for index = 1, math.min(#found, Config.Targets.Most) do
		targets[index] = found[index].body
	end
	return targets
end

local function startScene(activator: Body, targets: { Body })
	local player = activator.player
	hold(activator, false)
	for _, body in targets do
		hold(body, true)
	end
	scenes[player] = targets

	local untilKill = (Config.Targeting.KillAt - Config.Debug.StartAt) / Config.Debug.TimeScale
	task.delay(math.max(untilKill, 0), function()
		if scenes[player] ~= targets then
			return -- the scene was cut short
		end
		scenes[player] = nil
		for _, body in targets do
			release(body.player)
			-- Someone who died or respawned in the meantime has a different body by now.
			if body.player.Character == body.character and body.humanoid.Health > 0 then
				body.humanoid.Health = 0
			end
		end
	end)
end

-- Returns: allowed, seconds until the next activation is possible, and then
-- either the targets (empty when testing alone) or why it was refused.
activate.OnServerInvoke = function(player: Player): (boolean, number, any)
	local now = os.clock()
	local remaining = (readyAt[player] or 0) - now
	if remaining > 0 then
		return false, remaining, nil
	end
	local body = bodyOf(player)
	if holds[player] or not body then
		return false, 0, nil
	end
	local targets = findTargets(body)
	if #targets == 0 and not (Config.Debug.TestAlone and RunService:IsStudio()) then
		return false, 0, "No target"
	end

	readyAt[player] = now + Config.Cooldown
	startScene(body, targets)
	local players = {}
	for index, target in targets do
		players[index] = target.player
	end
	return true, Config.Cooldown, players
end

-- Only an activator can end a scene. A target asking to be let go is ignored.
finished.OnServerEvent:Connect(function(player: Player)
	if scenes[player] then
		endScene(player)
	elseif not isTarget(player) then
		release(player)
	end
end)

local function watch(player: Player)
	player.CharacterRemoving:Connect(function()
		endScene(player)
	end)
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	watch(player)
end
Players.PlayerRemoving:Connect(function(player)
	endScene(player)
	readyAt[player] = nil
end)

activate.Parent = package
finished.Parent = package
targeted.Parent = package
]==])
made.OverrideClient = make("LocalScript", "OverrideClient", nil, [==[
--!strict
-- The pill, the V key, asking the server for permission, and the message targets see.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any
local Director = require(package:WaitForChild("Director")) :: any
local TargetScreen = require(package:WaitForChild("TargetScreen")) :: any
local TestTargets = require(package:WaitForChild("TestTargets")) :: any
local activate = package:WaitForChild("Activate") :: RemoteFunction
local finished = package:WaitForChild("Finished") :: RemoteEvent
local targeted = package:WaitForChild("Targeted") :: RemoteEvent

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
local messageToken = 0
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

-- Shows a short message on the pill, then its normal text again.
local function say(message: string)
	messageToken += 1
	local token = messageToken
	pill.Text = message
	task.delay(1.2, function()
		if token == messageToken then
			pill.Text = Config.PillText
		end
	end)
end

-- The characters to copy: the server's targets, or stand-ins when testing alone.
local function charactersOf(players: { Player }): { Model }
	if #players == 0 then
		return TestTargets.get()
	end
	local characters = {}
	for _, player in players do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	return characters
end

local function tryActivate()
	if waiting or Director.isPlaying() then
		return
	end
	waiting = true
	local ok, allowed, seconds, detail = pcall(function()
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
		if detail then
			say(detail)
		end
		return
	end
	local started = Director.play(charactersOf(detail), function()
		finished:FireServer()
	end)
	if not started then
		finished:FireServer() -- died while asking: let the server unlock us
	end
end

targeted.OnClientEvent:Connect(function(held: boolean)
	if held then
		TargetScreen.show()
	else
		TargetScreen.hide()
	end
end)

UserInputService.InputBegan:Connect(function(input, handled)
	if not handled and input.KeyCode == Config.ActivateKey then
		tryActivate()
	end
end)
pill.Activated:Connect(tryActivate) -- touch screens have no V key
]==])
put(package, game:GetService("ReplicatedStorage"))
put(make("ModuleScript", "OVERRIDE_Handoff", nil, HANDOFF), game:GetService("ServerStorage"))
put(made.OverrideServer, game:GetService("ServerScriptService"))
put(made.OverrideClient, game:GetService("StarterPlayer").StarterPlayerScripts)
print("OVERRIDE pass 7 installed. Press Play, then V.")
