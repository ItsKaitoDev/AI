--!strict
-- Holds the set and the actors: a copy of your avatar and copies of 1 to 5 targets.
-- The real characters never leave their places on the map.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Actor = require(script.Parent.Actor)
local Config = require(script.Parent.Config)

local Stage = {}

local folder: Folder? = nil
local count = Config.Targets.Most

function Stage.origin(): CFrame
	return CFrame.new(Config.SetOrigin)
end

-- How many targets this scene has
function Stage.count(): number
	return count
end

-- When target `index` is taken over. Fewer targets share the same stretch of time.
function Stage.hitTime(index: number): number
	return Config.Beats.Takeover + (index - 1) * Config.TakeoverLength / count
end

-- When target `index` appears in the army
function Stage.arrivalTime(index: number): number
	return Config.ArmyFirst + (index - 1) * Config.ArmyLength / count
end

-- Where target `index` stands at the start, in set space, facing the hero.
function Stage.home(index: number): CFrame
	local angle = math.rad((index - (count + 1) / 2) * Config.Targets.SpacingDegrees)
	local position = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * Config.Targets.Distance
	return CFrame.lookAt(position, Vector3.zero)
end

-- Moves an actor so its feet are at `feet` (set space).
function Stage.place(actor: Actor.Actor, feet: CFrame)
	actor.model:PivotTo(Stage.origin() * feet * CFrame.new(0, actor.height, 0))
end

-- World positions of the hero's right and left hands, for R15 and R6
function Stage.hands(hero: Actor.Actor): (Vector3, Vector3)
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

-- The usable characters in a list, at most Config.Targets.Most of them
function Stage.usable(targets: { Model }): { Model }
	local list = {}
	for _, target in targets do
		if #list < Config.Targets.Most and Actor.usable(target) then
			table.insert(list, target)
		end
	end
	return list
end

-- targets must come from Stage.usable and hold at least one character.
function Stage.open(targets: { Model })
	count = #targets
	local set = folder or Instance.new("Folder")
	set.Name = "OverrideSet"
	folder = set

	local hero = Actor.clone(Players.LocalPlayer.Character :: Model, "Hero")
	local rigs = {}
	for index, target in targets do
		rigs[index] = Actor.rig(target, "Rig" .. index)
	end

	set.Parent = Workspace
	Stage.place(hero, CFrame.identity)
	hero.model.Parent = set
	for index, rig in rigs do
		Stage.place(rig, Stage.home(index))
		rig.model.Parent = set
	end

	return {
		folder = set,
		hero = hero,
		headY = hero.headY,
		rigs = rigs,
		close = function()
			hero.model:Destroy()
			for _, rig in rigs do
				rig.model:Destroy()
			end
			set.Parent = nil
		end,
	}
end

return Stage
