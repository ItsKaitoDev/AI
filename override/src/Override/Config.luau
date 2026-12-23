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
	{ Time = 10.9, Fade = 0.45, Peak = 0.7, Color = Color3.fromRGB(225, 255, 235) },
	{ Time = 13.7, Fade = 0.4, Peak = 0.5, Color = Color3.fromRGB(0, 255, 110) },
}

-- Blocks of picture tearing across the screen. Amount 1 shows about 24 small blocks.
Config.ScreenGlitches = {
	{ From = 6.6, To = 7.0, Amount = 1 },
	{ From = 7.0, To = 7.6, Amount = 0.35 },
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
