--!strict
-- PASS 1 STAND-INS. Gray blocks that show where and when things happen.
-- Later passes replace these one at a time with the real effects.
-- Everything is worked out from the clock, so any moment can be jumped to.

local Config = require(script.Parent.Parent.Config)
local Ease = require(script.Parent.Parent.Ease)
local Stage = require(script.Parent.Parent.Stage)

local Blocking = {}

local beats = Config.Beats
local ARMY_SPACING = 4
local ARMY_Z = 2
local HACKED = Color3.fromRGB(35, 35, 35)

local props: { [string]: any }? = nil

local function block(name: string, size: Vector3, shade: number): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = Color3.fromRGB(shade, shade, shade)
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

local function build(): { [string]: any }
	local built: { [string]: any } = {
		floor = block("Floor", Vector3.new(400, 1, 400), 70),
		keyboard = block("Keyboard", Vector3.new(3, 0.15, 1.2), 190),
		screen = block("MainScreen", Vector3.new(6, 2.7, 0.1), 210),
		leftPanel = block("LeftPanel", Vector3.new(3.6, 2, 0.1), 170),
		rightPanel = block("RightPanel", Vector3.new(2.4, 2, 0.1), 170),
		skull = block("Skull", Vector3.new(22, 30, 10), 200),
		leftEye = block("LeftEye", Vector3.new(5, 5, 1), 30),
		rightEye = block("RightEye", Vector3.new(5, 5, 1), 30),
		blast = block("Blast", Vector3.one, 235),
		columns = {},
		traces = {},
	}
	built.blast.Shape = Enum.PartType.Ball
	built.blast.Transparency = 0.35
	for index = 1, 28 do
		local column = block("Column", Vector3.new(4, 50 + (index * 37) % 40, 1), 95 + (index * 29) % 40)
		local angle = index / 28 * math.pi * 2
		local spot = Vector3.new(math.sin(angle), 0, math.cos(angle)) * 100 + Vector3.new(0, column.Size.Y / 2, 0)
		column.CFrame = Stage.origin() * CFrame.lookAt(spot, Vector3.new(0, spot.Y, 0))
		built.columns[index] = column
	end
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
	p.floor.CFrame = origin * CFrame.new(0, -0.5, 0)
	p.keyboard.CFrame = origin * CFrame.new(0, 2.6 * s, -1.9 * s) * CFrame.Angles(math.rad(12), 0, 0)
	p.screen.CFrame = origin * CFrame.new(-3.5 * s, 3.8 * s, -5.6 * s) * CFrame.Angles(0, math.rad(-8), 0)
	p.leftPanel.CFrame = origin * CFrame.new(-10.3 * s, 3.1 * s, -6.6 * s) * CFrame.Angles(0, math.rad(35), 0)
	p.rightPanel.CFrame = origin * CFrame.new(2 * s, 2.2 * s, -4 * s) * CFrame.Angles(0, math.rad(-25), 0) * CFrame.Angles(math.rad(-30), 0, 0)
	p.floor.Parent = ctx.folder
	for _, column in p.columns do
		column.Parent = ctx.folder
	end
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

return Blocking
