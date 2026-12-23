--!strict
-- Builds the actors: a local copy of your avatar and five R6 dummies.
-- Your real character never leaves its place on the map.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)

local Stage = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
	colors: { [BasePart]: Color3 }, -- original part colors (dummies only)
}

local folder: Folder? = nil
local dummies: { Actor } = {}

local function makeDummy(index: number): Actor
	local model = Instance.new("Model")
	model.Name = "Rig" .. index

	local yellow = Color3.fromRGB(245, 205, 48)
	local brown = Color3.fromRGB(170, 85, 40)
	local gray = Color3.fromRGB(163, 162, 165)
	local colors: { [BasePart]: Color3 } = {}

	local function part(name: string, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		colors[p] = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.Parent = model
		return p
	end

	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), gray)
	root.Transparency = 1
	root.Anchored = true
	local torso = part("Torso", Vector3.new(2, 2, 1), brown)
	local head = part("Head", Vector3.new(2, 1, 1), yellow)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	mesh.Parent = head

	local function joint(name: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = a
		motor.Part1 = b
		motor.C0 = c0
		motor.C1 = c1
		motor.Parent = a
	end

	-- Standard R6 joints, so ordinary R6 animations will play on these rigs.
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

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = model
	Instance.new("Animator").Parent = humanoid

	model.PrimaryPart = root
	return { model = model, root = root, height = 3, colors = colors }
end

local function cloneHero(character: Model): (Actor, number)
	local wasArchivable = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = wasArchivable
	model.Name = "Hero"

	for _, item in model:GetDescendants() do
		if
			item:IsA("LuaSourceContainer")
			or item:IsA("Tool")
			or item:IsA("ForceField")
			or item:IsA("Sound")
			or item:IsA("BillboardGui")
			or item:IsA("BodyMover")
		then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			-- First-person players have their own body hidden; the copy must show.
			item.LocalTransparencyModifier = 0
		end
	end

	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = model:FindFirstChild("Head") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root.Anchored = true
	model.PrimaryPart = root
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

	-- Height of the root part above the floor when standing.
	local height = root.Size.Y / 2 + humanoid.HipHeight
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = model:FindFirstChild("Left Leg") :: BasePart?
		height += if leg then leg.Size.Y else 2
	end
	local headY = height + root.Size.Y / 2 + head.Size.Y / 2
	return { model = model, root = root, height = height, colors = {} }, headY
end

function Stage.origin(): CFrame
	return CFrame.new(Config.SetOrigin)
end

-- Where dummy `index` stands at the start, in set space, facing the hero.
function Stage.dummyHome(index: number): CFrame
	local middle = (Config.Dummies.Count + 1) / 2
	local angle = math.rad((index - middle) * Config.Dummies.SpacingDegrees)
	local position = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * Config.Dummies.Distance
	return CFrame.lookAt(position, Vector3.zero)
end

-- Moves an actor so its feet are at `feet` (set space).
function Stage.place(actor: Actor, feet: CFrame)
	actor.model:PivotTo(Stage.origin() * feet * CFrame.new(0, actor.height, 0))
end

function Stage.show(instance: Instance, visible: boolean)
	local parent = if visible then folder else nil
	if instance.Parent ~= parent then
		instance.Parent = parent
	end
end

function Stage.open()
	local character = Players.LocalPlayer.Character :: Model
	local hero, headY = cloneHero(character)

	-- The folder and dummies are built once and reused on later activations.
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "OverrideSet"
		folder = created
		for index = 1, Config.Dummies.Count do
			dummies[index] = makeDummy(index)
		end
	end
	local set = folder :: Folder
	set.Parent = Workspace

	Stage.place(hero, CFrame.identity)
	hero.model.Parent = set
	for index, dummy in dummies do
		Stage.place(dummy, Stage.dummyHome(index))
		dummy.model.Parent = set
	end

	return {
		folder = set,
		hero = hero,
		headY = headY,
		dummies = dummies,
		close = function()
			hero.model:Destroy()
			set.Parent = nil
		end,
	}
end

return Stage
