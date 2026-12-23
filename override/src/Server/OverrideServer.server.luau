--!strict
-- Decides who may activate and who gets hit, holds everyone still, kills the
-- targets at the explosion, and always lets everyone else go again.
-- It creates no visuals, and it never trusts a client about any of this.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any

local GRACE = 3 -- extra seconds before the server releases a player whose client went quiet

local activate = Instance.new("RemoteFunction")
activate.Name = "Activate"
local finished = Instance.new("RemoteEvent")
finished.Name = "Finished"
local targeted = Instance.new("RemoteEvent") -- tells a target to show or clear the message
targeted.Name = "Targeted"

type Body = { player: Player, character: Model, humanoid: Humanoid, root: BasePart }

local readyAt: { [Player]: number } = {}
local holds: { [Player]: () -> () } = {} -- everyone being held: activators and targets
local scenes: { [Player]: { Body } } = {} -- activator -> targets still waiting to die

-- The player's living body, or nil if there is nothing usable right now.
local function bodyOf(player: Player): Body?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or not root or not root:IsA("BasePart") then
		return nil
	end
	-- Holding a seated player would freeze the whole vehicle.
	if humanoid.Health <= 0 or humanoid.SeatPart then
		return nil
	end
	return { player = player, character = character, humanoid = humanoid, root = root }
end

local function release(player: Player)
	local undo = holds[player]
	if undo then
		holds[player] = nil
		undo()
	end
end

local function isTarget(player: Player): boolean
	for _, targets in scenes do
		for _, body in targets do
			if body.player == player then
				return true
			end
		end
	end
	return false
end

-- Ends the activator's part. Targets who are still waiting to die are spared.
local function endScene(player: Player)
	local targets = scenes[player]
	if targets then
		scenes[player] = nil
		for _, body in targets do
			release(body.player)
		end
	end
	release(player)
end

local function hold(body: Body, asTarget: boolean)
	local player, humanoid, root = body.player, body.humanoid, body.root
	local wasAnchored = root.Anchored
	root.Anchored = true

	local connections = {
		humanoid.Died:Connect(function()
			endScene(player)
		end),
	}
	if asTarget then
		targeted:FireClient(player, true)
		humanoid:UnequipTools()
		table.insert(
			connections,
			body.character.ChildAdded:Connect(function(item)
				if item:IsA("Tool") then
					task.defer(function()
						humanoid:UnequipTools()
					end)
				end
			end)
		)
	end

	local function undo()
		for _, connection in connections do
			connection:Disconnect()
		end
		if asTarget then
			targeted:FireClient(player, false)
		end
		if root.Parent then
			root.Anchored = wasAnchored
			if not wasAnchored then
				pcall(function()
					root:SetNetworkOwner(player)
				end)
			end
		end
	end
	holds[player] = undo

	task.delay(Config.Duration / Config.Debug.TimeScale + GRACE, function()
		if holds[player] == undo then
			release(player)
		end
	end)
end

-- The nearest living players in front of the activator
local function findTargets(from: Body): { Body }
	local rules = Config.Targeting
	local view = from.root.CFrame
	local ahead = view.LookVector * Vector3.new(1, 0, 1)
	local narrowest = math.cos(math.rad(rules.Angle / 2))
	local found: { { body: Body, distance: number } } = {}
	for _, player in Players:GetPlayers() do
		local body = if player ~= from.player and not holds[player] then bodyOf(player) else nil
		-- A ForceField means the player has only just spawned.
		if body and not body.character:FindFirstChildOfClass("ForceField") then
			local offset = body.root.Position - view.Position
			local flat = offset * Vector3.new(1, 0, 1)
			local inFront = flat.Magnitude < 1
				or ahead.Magnitude < 0.01
				or flat.Unit:Dot(ahead.Unit) >= narrowest
			if inFront and offset.Magnitude <= rules.Range then
				table.insert(found, { body = body, distance = offset.Magnitude })
			end
		end
	end
	table.sort(found, function(a, b)
		return a.distance < b.distance
	end)
	local targets = {}
	for index = 1, math.min(#found, Config.Targets.Most) do
		targets[index] = found[index].body
	end
	return targets
end

local function startScene(activator: Body, targets: { Body })
	local player = activator.player
	hold(activator, false)
	for _, body in targets do
		hold(body, true)
	end
	scenes[player] = targets

	local untilKill = (Config.Targeting.KillAt - Config.Debug.StartAt) / Config.Debug.TimeScale
	task.delay(math.max(untilKill, 0), function()
		if scenes[player] ~= targets then
			return -- the scene was cut short
		end
		scenes[player] = nil
		for _, body in targets do
			release(body.player)
			-- Someone who died or respawned in the meantime has a different body by now.
			if body.player.Character == body.character and body.humanoid.Health > 0 then
				body.humanoid.Health = 0
			end
		end
	end)
end

-- Returns: allowed, seconds until the next activation is possible, and then
-- either the targets (empty when testing alone) or why it was refused.
activate.OnServerInvoke = function(player: Player): (boolean, number, any)
	local now = os.clock()
	local remaining = (readyAt[player] or 0) - now
	if remaining > 0 then
		return false, remaining, nil
	end
	local body = bodyOf(player)
	if holds[player] or not body then
		return false, 0, nil
	end
	local targets = findTargets(body)
	if #targets == 0 and not (Config.Debug.TestAlone and RunService:IsStudio()) then
		return false, 0, "No target"
	end

	readyAt[player] = now + Config.Cooldown
	startScene(body, targets)
	local players = {}
	for index, target in targets do
		players[index] = target.player
	end
	return true, Config.Cooldown, players
end

-- Only an activator can end a scene. A target asking to be let go is ignored.
finished.OnServerEvent:Connect(function(player: Player)
	if scenes[player] then
		endScene(player)
	elseif not isTarget(player) then
		release(player)
	end
end)

local function watch(player: Player)
	player.CharacterRemoving:Connect(function()
		endScene(player)
	end)
end
Players.PlayerAdded:Connect(watch)
for _, player in Players:GetPlayers() do
	watch(player)
end
Players.PlayerRemoving:Connect(function(player)
	endScene(player)
	readyAt[player] = nil
end)

activate.Parent = package
finished.Parent = package
targeted.Parent = package
