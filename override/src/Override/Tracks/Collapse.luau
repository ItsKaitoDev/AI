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
