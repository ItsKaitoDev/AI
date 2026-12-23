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
