--!strict
-- Builds the actors: a local copy of your avatar and five R6 dummies.
-- Your real character never leaves its place on the map.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.Config)
local Draw = require(script.Parent.Draw)

local Stage = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
}

export type Dummy = Actor & {
	colors: { [BasePart]: Color3 }, -- original body colors
	limbs: { BasePart }, -- torso, arms and legs
	eyes: { BasePart }, -- glowing, hidden until hacked
	face: { BasePart }, -- plain face, hidden once hacked
	joints: { [string]: { motor: Motor6D, rest: CFrame } },
	emblem: SurfaceGui,
	outline: Highlight,
}

local folder: Folder? = nil
local dummies: { Dummy } = {}

-- Chest emblem, one character per pixel
local SKULL = {
	"..#######..",
	".#########.",
	"###########",
	"###########",
	"#...###...#",
	"#...###...#",
	"#...###...#",
	"#####.#####",
	".###...###.",
	"..#######..",
	"..#.#.#.#..",
	"..#.#.#.#..",
}

local function makeEmblem(torso: BasePart): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Emblem"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Enabled = false
	gui.Parent = torso
	local canvas = { parent = gui, width = 120, height = 120 }
	local hot, green = Config.Look.Hot, Config.Look.Green
	for row, text in SKULL do
		-- Merge neighboring pixels into one bar
		local from = 1
		while from <= #text do
			local first, last = string.find(text, "#+", from)
			if not first or not last then
				break
			end
			Draw.box(canvas, 38 + (first - 1) * 4, 34 + (row - 1) * 4, (last - first + 1) * 4, 4.2, hot)
			from = last + 1
		end
	end
	for _, side in { -1, 1 } do
		Draw.outline(canvas, { 60 + side * 28, 52, 60 + side * 40, 52, 60 + side * 50, 40, 60 + side * 50, 20 }, 1.6, green)
		Draw.outline(canvas, { 60 + side * 28, 66, 60 + side * 44, 66, 60 + side * 50, 74, 60 + side * 50, 98 }, 1.6, green)
	end
	return gui
end

local function makeDummy(index: number): Dummy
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

	local joints: { [string]: { motor: Motor6D, rest: CFrame } } = {}
	local function joint(name: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
		local motor = Instance.new("Motor6D")
		motor.Name = name
		motor.Part0 = a
		motor.Part1 = b
		motor.C0 = c0
		motor.C1 = c1
		motor.Parent = a
		joints[name] = { motor = motor, rest = c0 }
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

	local limbs: { BasePart } = {}
	for _, item in model:GetChildren() do
		if item:IsA("BasePart") and item ~= root then
			colors[item] = item.Color
			if item ~= head then
				table.insert(limbs, item)
			end
		end
	end

	-- Two faces on the front of the head: a plain one, and glowing slanted eyes.
	local function feature(name: string, size: Vector3, color: Color3, x: number, y: number, tilt: number, glowing: boolean): BasePart
		local p = part(name, size, color)
		if glowing then
			p.Material = Enum.Material.Neon
			p.Transparency = 1
			local oval = Instance.new("SpecialMesh")
			oval.MeshType = Enum.MeshType.Sphere
			oval.Parent = p
		end
		joint(name, head, p, CFrame.new(x, y, -0.58) * CFrame.Angles(0, -x * 0.7, math.rad(tilt)), CFrame.identity)
		return p
	end
	local dark = Color3.fromRGB(20, 20, 20)
	local face = {
		feature("FaceLeft", Vector3.new(0.09, 0.2, 0.06), dark, -0.2, 0.12, 0, false),
		feature("FaceRight", Vector3.new(0.09, 0.2, 0.06), dark, 0.2, 0.12, 0, false),
		feature("Mouth", Vector3.new(0.4, 0.05, 0.06), dark, 0, -0.22, 0, false),
	}
	local eyes = {
		feature("EyeLeft", Vector3.new(0.4, 0.24, 0.12), Config.Look.Hot, -0.27, 0.12, 24, true),
		feature("EyeRight", Vector3.new(0.4, 0.24, 0.12), Config.Look.Hot, 0.27, 0.12, -24, true),
	}

	local outline = Instance.new("Highlight")
	outline.FillColor = Config.Look.Green
	outline.FillTransparency = 1
	outline.OutlineColor = Config.Look.Green
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Enabled = false
	outline.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = model
	Instance.new("Animator").Parent = humanoid

	model.PrimaryPart = root
	return {
		model = model,
		root = root,
		height = 3,
		colors = colors,
		limbs = limbs,
		eyes = eyes,
		face = face,
		joints = joints,
		emblem = makeEmblem(torso),
		outline = outline,
	}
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
	return { model = model, root = root, height = height }, headY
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

-- World positions of the hero's right and left hands, for R15 and R6
function Stage.hands(hero: Actor): (Vector3, Vector3)
	local function palm(r15: string, r6: string): Vector3
		local part = hero.model:FindFirstChild(r15) or hero.model:FindFirstChild(r6)
		if part and part:IsA("BasePart") then
			return (part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)).Position
		end
		return hero.root.Position
	end
	return palm("RightHand", "Right Arm"), palm("LeftHand", "Left Arm")
end

function Stage.show(instance: Instance, visible: boolean)
	local parent = if visible then folder else nil
	if instance.Parent ~= parent then
		instance.Parent = parent
	end
end

-- Built once and reused on later activations.
function Stage.prepare()
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "OverrideSet"
		folder = created
		for index = 1, Config.Dummies.Count do
			dummies[index] = makeDummy(index)
		end
	end
end

function Stage.dummies(): { Dummy }
	return dummies
end

function Stage.open()
	local character = Players.LocalPlayer.Character :: Model
	local hero, headY = cloneHero(character)

	Stage.prepare()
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
