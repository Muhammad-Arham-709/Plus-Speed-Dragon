--[[
	SpeedService

	Owns the "StatSpeed" progression stat. Every Heartbeat, reads each
	player's actual physics velocity (flattened to XZ so falling/jumping
	doesn't inflate it), smooths it with an exponential moving average so
	frame-to-frame noise doesn't cause jumpy gains, then accumulates
	StatSpeed continuously (smoothedSpeed * dt) instead of sampling raw
	position deltas. This is what makes the climb feel smooth.

	StatSpeed and WalkSpeed are deliberately two different numbers:
		StatSpeed  -> progression currency. Grows from smoothed movement
		              speed, scaled by Rebirth/Dragon multipliers.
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

-- exponentially-smoothed speed (studs/sec) per player
local smoothedSpeed = {}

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
	smoothedSpeed[player] = 0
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

local function onHeartbeat(dt: number)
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
			smoothedSpeed[player] = 0
			continue
		end

		-- flatten velocity to XZ so falling/jumping doesn't inflate the reading
		local velocity = root.AssemblyLinearVelocity
		local flatVelocity = Vector3.new(velocity.X, 0, velocity.Z)
		local rawSpeed = flatVelocity.Magnitude

		local previous = smoothedSpeed[player] or 0
		local smoothed = previous + (rawSpeed - previous) * SpeedConfig.SMOOTHING_FACTOR
		smoothedSpeed[player] = smoothed

		if smoothed < SpeedConfig.VELOCITY_EPSILON then
			continue
		end

		local gain = smoothed * dt * SpeedConfig.SPEED_PER_STUD * getMultiplier(player)
		addStatSpeed(player, gain)
	end
end

function SpeedService.Start()
	Players.PlayerAdded:Connect(function(player)
		initPlayer(player)
		smoothedSpeed[player] = 0
		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		smoothedSpeed[player] = nil
	end)

	RunService.Heartbeat:Connect(onHeartbeat)
end

return SpeedService