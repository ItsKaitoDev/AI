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
