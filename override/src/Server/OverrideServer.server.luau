--!strict
-- Decides who may activate, holds them still, and always lets them go again.
-- It creates no visuals.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local package = ReplicatedStorage:WaitForChild("Override")
local Config = require(package:WaitForChild("Config")) :: any

local GRACE = 3 -- extra seconds before the server releases a player whose client went quiet

local activate = Instance.new("RemoteFunction")
activate.Name = "Activate"
local finished = Instance.new("RemoteEvent")
finished.Name = "Finished"

local readyAt: { [Player]: number } = {}
local releases: { [Player]: () -> () } = {}

local function release(player: Player)
	local undo = releases[player]
	if undo then
		releases[player] = nil
		undo()
	end
end

local function hold(player: Player, humanoid: Humanoid, root: BasePart)
	local wasAnchored = root.Anchored
	root.Anchored = true

	local died = humanoid.Died:Connect(function()
		release(player)
	end)
	local function undo()
		died:Disconnect()
		if root.Parent then
			root.Anchored = wasAnchored
			if not wasAnchored then
				pcall(function()
					root:SetNetworkOwner(player)
				end)
			end
		end
	end
	releases[player] = undo

	task.delay(Config.Duration / Config.Debug.TimeScale + GRACE, function()
		if releases[player] == undo then
			release(player)
		end
	end)
end

-- Returns: allowed, seconds until the next activation is possible.
activate.OnServerInvoke = function(player: Player): (boolean, number)
	local now = os.clock()
	local remaining = (readyAt[player] or 0) - now
	if remaining > 0 then
		return false, remaining
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if releases[player] or not humanoid or not root or not root:IsA("BasePart") then
		return false, 0
	end
	-- Holding a seated player would freeze the whole vehicle.
	if humanoid.Health <= 0 or humanoid.SeatPart then
		return false, 0
	end

	readyAt[player] = now + Config.Cooldown
	hold(player, humanoid, root)
	return true, Config.Cooldown
end

finished.OnServerEvent:Connect(release)

Players.PlayerAdded:Connect(function(player)
	player.CharacterRemoving:Connect(function()
		release(player)
	end)
end)
for _, player in Players:GetPlayers() do
	player.CharacterRemoving:Connect(function()
		release(player)
	end)
end
Players.PlayerRemoving:Connect(function(player)
	release(player)
	readyAt[player] = nil
end)

activate.Parent = package
finished.Parent = package
