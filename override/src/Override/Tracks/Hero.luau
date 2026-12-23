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
