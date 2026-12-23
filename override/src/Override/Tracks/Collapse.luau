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
