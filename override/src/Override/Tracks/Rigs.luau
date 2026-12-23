--!strict
-- The targets: where they are, how they move, and the takeover effect.

local Actor = require(script.Parent.Parent.Actor)
local Config = require(script.Parent.Parent.Config)
local Draw = require(script.Parent.Parent.Draw)
local Ease = require(script.Parent.Parent.Ease)
local Flare = require(script.Parent.Parent.Flare)
local Glitch = require(script.Parent.Parent.Glitch)
local Make = require(script.Parent.Parent.Make)
local Pose = require(script.Parent.Parent.Pose)
local Stage = require(script.Parent.Parent.Stage)

local Rigs = {}

local beats = Config.Beats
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
	for index = 1, Config.Targets.Most do
		local part, gui = makeBracket(created)
		local bar = Make.part("ScanBar", Vector3.new(4.2, 0.1, 1.7), Config.Look.Hot, Enum.Material.Neon)
		local shells = {}
		for i = 1, MOST_LIMBS do
			shells[i] = Make.part("Shell", Vector3.one, Config.Look.Green, Enum.Material.Neon)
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
	for _, effect in effects do
		effect.stage = 0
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

local function updateRig(rig: Actor.Rig, effect: Effect, index: number, t: number)
	local origin = Stage.origin()
	local feet = Rigs.position(index, t)
	-- In COLLAPSE the body gives way to flying slices.
	local tearing = t >= beats.Collapse and t < beats.SkullForms
	Stage.show(rig.model, feet ~= nil and not (tearing and t >= beats.Collapse + 0.35))
	if not feet then
		effect.glitch:hide()
		effect.flare:hide()
		effect.bracket.Enabled = false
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
	local scan = Ease.span(age, SCAN_START, SCAN_END)
	local scanning = scan > 0 and scan < 1
	local tall = rig.scale
	local middle = origin * feet * CFrame.new(0, 2.6 * tall, 0)
	local barY = (5.3 - scan * 5.4) * tall
	Stage.show(effect.bar, scanning)
	if scanning then
		effect.bar.CFrame = origin * feet * CFrame.new(0, barY, 0)
		effect.flare:set(effect.bar.Position, 13, 0.7)
	else
		effect.flare:hide()
	end
	setStage(rig, effect, if scan >= 1 then 2 elseif scan > 0.18 then 1 else 0)
	local shellColor = Config.Look.Green:Lerp(Config.Look.HackedBody, Ease.span(scan, 0.35, 1) * 0.85)
	for limb, shell in effect.shells do
		local body = if scanning then rig.limbs[limb] else nil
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
			shell.Color = shellColor
		end
	end

	-- Green outline once converted, with a solid flash of green on arrival in the army
	rig.outline.Enabled = scan >= 1
	rig.outline.FillTransparency = if arrival < 0.45 then 0.15 + 0.85 * arrival / 0.45 else 1

	effect.glitch:draw(middle, Vector3.new(6, 5.6 * tall, 2.4), if tearing then 1 else math.min(shock * 1.3, 1), t + index * 0.013)

	-- Targeting bracket snaps down onto the target, holds, and vanishes
	local since = math.min(age, arrival)
	if t >= beats.Army then
		since = arrival
	end
	local framed = since > -0.12 and since < 0.4
	effect.bracket.Enabled = framed
	if framed then
		local zoom = 1 + 0.8 * (1 - Ease.outCubic(Ease.span(since, -0.12, 0.06)))
		effect.bracketPart.CFrame = middle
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
		effect.glitch:hide()
		effect.flare:hide()
		effect.bracket.Enabled = false
		effect.bar.Parent = nil
		for _, shell in effect.shells do
			shell.Parent = nil
		end
	end
end

return Rigs
