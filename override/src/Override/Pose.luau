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
