--[[
	LevelService

	Two jobs:
	1. Convert StatSpeed thresholds into permanent Level ups.
	2. Convert Level (+ Rebirth/Dragon multipliers) into the character's
	   actual Humanoid.WalkSpeed - this is "PlayerSpeed", distinct from
	   the StatSpeed progression currency.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SpeedConfig = require(Shared.Config.SpeedConfig)

local LevelService = {}

local function highestLevelForStatSpeed(statSpeed: number): number
	local level = 1
	for lvl, threshold in pairs(SpeedConfig.LEVEL_THRESHOLDS) do
		if statSpeed >= threshold and lvl > level then
			level = lvl
		end
	end
	return level
end

local function walkSpeedForLevel(level: number): number
	local ws = SpeedConfig.BASE_WALKSPEED + (level - 1) * SpeedConfig.WALKSPEED_PER_LEVEL
	return math.min(ws, SpeedConfig.MAX_LEVEL_WALKSPEED)
end

-- Applies the player's current Level + Rebirth/Dragon multipliers to
-- whatever character they currently have.
function LevelService.ApplyWalkSpeed(player: Player, character: Model?)
	character = character or player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local level = player:GetAttribute("Level") or 1
	local rebirthMult = player:GetAttribute("RebirthMultiplier") or 1
	local dragonMult = player:GetAttribute("DragonMultiplier") or 1

	local baseForLevel = walkSpeedForLevel(level)
	humanoid.WalkSpeed = baseForLevel * rebirthMult * dragonMult
end

-- Called by SpeedService every time StatSpeed changes.
function LevelService.CheckForLevelUp(player: Player, currentStatSpeed: number)
	local currentLevel = player:GetAttribute("Level") or 1
	local newLevel = highestLevelForStatSpeed(currentStatSpeed)

	if newLevel > currentLevel then
		player:SetAttribute("Level", newLevel)
		LevelService.ApplyWalkSpeed(player)
	end
end

return LevelService
