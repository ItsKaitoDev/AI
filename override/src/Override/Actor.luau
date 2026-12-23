--!strict
-- Makes the local copies the scene uses. Works with any R6 or R15 character.
-- The original character is never changed.

local Config = require(script.Parent.Config)
local Draw = require(script.Parent.Draw)
local Pose = require(script.Parent.Pose)

local Actor = {}

export type Actor = {
	model: Model,
	root: BasePart,
	height: number, -- root part above the floor
	headY: number, -- middle of the head above the floor
	scale: number, -- 1 is a standard R6 body
	joints: Pose.Joints,
}

-- An actor that can be taken over
export type Rig = Actor & {
	parts: { BasePart }, -- everything that shows, for fading the whole body
	limbs: { BasePart }, -- body parts except the head
	eyes: { BasePart }, -- glowing, hidden until hacked
	emblem: SurfaceGui,
	outline: Highlight,
	headSkin: { Instance }, -- turns black first
	bodySkin: { Instance },
}

-- Not wanted on a copy
local REMOVE = {
	"LuaSourceContainer", "Tool", "ForceField", "Sound", "BillboardGui", "BodyMover",
	"ParticleEmitter", "Trail", "Highlight", "BodyColors",
}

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

function Actor.usable(character: any): boolean
	if typeof(character) ~= "Instance" or not character:IsA("Model") then
		return false
	end
	local root, head = character:FindFirstChild("HumanoidRootPart"), character:FindFirstChild("Head")
	return root ~= nil
		and head ~= nil
		and root:IsA("BasePart")
		and head:IsA("BasePart")
		and character:FindFirstChildOfClass("Humanoid") ~= nil
end

function Actor.clone(character: Model, name: string): Actor
	local wasArchivable = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = wasArchivable
	model.Name = name

	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide = false
			item.CanTouch = false
			item.CanQuery = false
			-- First-person players have their own body hidden; the copy must show.
			item.LocalTransparencyModifier = 0
		else
			for _, class in REMOVE do
				if item:IsA(class) then
					item:Destroy()
					break
				end
			end
		end
	end

	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local head = model:FindFirstChild("Head") :: BasePart
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	root.Anchored = true
	model.PrimaryPart = root
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff

	-- Height of the root part above the floor when standing
	local height = root.Size.Y / 2 + humanoid.HipHeight
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = model:FindFirstChild("Left Leg") :: BasePart?
		height += if leg then leg.Size.Y else 2
	end
	local headY = height + root.Size.Y / 2 + head.Size.Y / 2
	return {
		model = model,
		root = root,
		height = height,
		headY = headY,
		scale = headY / 4.5,
		joints = Pose.joints(model, height),
	}
end

local function attach(part: BasePart, to: BasePart, offset: CFrame, model: Model)
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	local weld = Instance.new("Weld")
	weld.Part0 = to
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = model
end

local function makeEmblem(model: Model, torso: BasePart): SurfaceGui
	-- On its own clear plate, so it looks the same on flat and curved chests.
	local size = math.min(torso.Size.X, 2.4)
	local plate = Instance.new("Part")
	plate.Name = "EmblemPlate"
	plate.Transparency = 1
	plate.Size = Vector3.new(size, size, 0.05)
	attach(plate, torso, CFrame.new(0, 0, -torso.Size.Z / 2 - 0.05), model)

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Emblem"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0
	gui.Brightness = 1.8
	gui.Enabled = false
	gui.Parent = plate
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

local function makeEyes(model: Model, head: BasePart): { BasePart }
	-- R6 heads are drawn by a mesh that is a different size from the part.
	local size = head.Size
	local mesh = head:FindFirstChildOfClass("SpecialMesh")
	local tall = if mesh then size.Y * 1.25 else size.Y
	local deep = if mesh then size.Y * 1.25 else size.Z
	local unit = tall / 1.25
	local eyes = {}
	for index, side in { -1, 1 } do
		local eye = Instance.new("Part")
		eye.Name = "HackedEye"
		eye.Size = Vector3.new(0.4, 0.24, 0.12) * unit
		eye.Color = Config.Look.Hot
		eye.Material = Enum.Material.Neon
		eye.Transparency = 1
		local oval = Instance.new("SpecialMesh")
		oval.MeshType = Enum.MeshType.Sphere
		oval.Parent = eye
		local place = CFrame.new(side * 0.27 * unit, 0.12 * unit, -deep * 0.465)
		attach(eye, head, place * CFrame.Angles(0, -side * 0.19, math.rad(-side * 24)), model)
		eyes[index] = eye
	end
	return eyes
end

function Actor.rig(character: Model, name: string): Rig
	local rig = Actor.clone(character, name) :: any
	local model: Model = rig.model
	local head = model:FindFirstChild("Head") :: BasePart
	local torso = (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or rig.root) :: BasePart

	-- Listed before the eyes and emblem are added, because those stay bright.
	rig.limbs, rig.headSkin, rig.bodySkin = {}, {}, {}
	for _, item in model:GetDescendants() do
		if item == head or item:IsDescendantOf(head) or item:FindFirstAncestorOfClass("Accessory") then
			table.insert(rig.headSkin, item)
		else
			table.insert(rig.bodySkin, item)
		end
		if item:IsA("BasePart") and item.Parent == model and item ~= rig.root and item ~= head and item.Size.Magnitude > 0.6 then
			table.insert(rig.limbs, item)
		end
	end

	rig.eyes = makeEyes(model, head)
	rig.emblem = makeEmblem(model, torso)
	local outline = Instance.new("Highlight")
	outline.FillColor = Config.Look.Green
	outline.FillTransparency = 1
	outline.OutlineColor = Config.Look.Green
	outline.OutlineTransparency = 0
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Enabled = false
	outline.Parent = model
	rig.outline = outline
	rig.parts = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(rig.parts, item)
		end
	end
	return rig
end

-- Turns parts of a copy into the black hacked body. The copy is thrown away
-- after the scene, so nothing has to be turned back.
function Actor.blacken(items: { Instance })
	for _, item in items do
		if item:IsA("BasePart") then
			item.Color = Config.Look.HackedBody
			item.Material = Enum.Material.SmoothPlastic
			if item:IsA("MeshPart") then
				item.TextureID = ""
			end
		elseif item:IsA("SpecialMesh") then
			item.TextureId = ""
		elseif item:IsA("Decal") then
			item.Transparency = 1
		elseif item:IsA("SurfaceAppearance") or item:IsA("Clothing") or item:IsA("ShirtGraphic") then
			item:Destroy()
		end
	end
end

return Actor
