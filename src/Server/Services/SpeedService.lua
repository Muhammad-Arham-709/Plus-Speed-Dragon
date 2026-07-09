--[[
	SpeedService

	Owns the "StatSpeed" progression stat. StatSpeed is DISTANCE-based, not
	time-based: it only grows while a player is actually moving on the
	ground, measured every Heartbeat via HumanoidRootPart position delta.

	Crossing a Level threshold (SpeedConfig.LEVEL_THRESHOLDS) permanently
	raises the player's Level, which is handed off to LevelService to raise
	the character's real Humanoid.WalkSpeed ("PlayerSpeed").

	StatSpeed and WalkSpeed are deliberately two different numbers:
		StatSpeed  -> progression currency. Grows from distance walked,
		              scaled by Rebirth/Dragon multipliers.
		WalkSpeed  -> the literal move speed of the character. Grows from
		              Level, then gets the same multipliers layered on top.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpeedConfig = require(Shared.Config.SpeedConfig)

local LevelService = require(script.Parent.LevelService)

local SpeedService = {}

-- last known HumanoidRootPart position per player, used to compute distance delta
local lastPosition = {}

local function getMultiplier(player: Player): number
	local rebirthMult = player:GetAttribute("RebirthMultiplier") or 1
	local dragonMult = player:GetAttribute("DragonMultiplier") or 1
	return rebirthMult * dragonMult
end

local function initPlayer(player: Player)
	if player:GetAttribute("StatSpeed") == nil then
		player:SetAttribute("StatSpeed", 0)
	end
	if player:GetAttribute("Level") == nil then
		player:SetAttribute("Level", 1)
	end
	if player:GetAttribute("RebirthMultiplier") == nil then
		player:SetAttribute("RebirthMultiplier", 1)
	end
	if player:GetAttribute("DragonMultiplier") == nil then
		player:SetAttribute("DragonMultiplier", 1)
	end
end

local function onCharacterAdded(player: Player, character: Model)
	local root = character:WaitForChild("HumanoidRootPart")
	lastPosition[player] = root.Position

	-- re-apply whatever WalkSpeed the player has already earned to the new character
	LevelService.ApplyWalkSpeed(player, character)
end

local function addStatSpeed(player: Player, amount: number)
	if amount <= 0 then
		return
	end

	local current = player:GetAttribute("StatSpeed") or 0
	local newTotal = current + amount
	player:SetAttribute("StatSpeed", newTotal)

	-- LevelService decides whether this crossed a threshold and, if so,
	-- bumps Level + recalculates WalkSpeed
	LevelService.CheckForLevelUp(player, newTotal)
end

local function onHeartbeat()
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then
			continue
		end

		local root = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then
			continue
		end

		-- ignore seated players so sitting in a vehicle/seat can't farm StatSpeed
		if humanoid.Sit then
			lastPosition[player] = root.Position
			continue
		end

		local last = lastPosition[player]
		lastPosition[player] = root.Position
		if not last then
			continue
		end

		-- flatten to XZ so falling/jumping doesn't inflate distance
		local delta = Vector3.new(root.Position.X - last.X, 0, root.Position.Z - last.Z)
		local distance = delta.Magnitude

		if distance < SpeedConfig.MIN_DELTA_THRESHOLD then
			continue
		end

		local gain = distance * SpeedConfig.SPEED_PER_STUD * getMultiplier(player)
		addStatSpeed(player, gain)
	end
end

function SpeedService.Start()
	Players.PlayerAdded:Connect(function(player)
		initPlayer(player)
		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastPosition[player] = nil
	end)

	RunService.Heartbeat:Connect(onHeartbeat)
end

return SpeedService
