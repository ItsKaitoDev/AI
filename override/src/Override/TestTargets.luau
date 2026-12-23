--!strict
-- Stand-in targets for testing, chosen in Config.Debug.TestTargets.
-- Real targets will replace this: pass Director.play any list of 1 to 5 characters.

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
