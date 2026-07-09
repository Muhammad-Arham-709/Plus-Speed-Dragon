--[[
	RebirthService

	Handles the single Rebirth button (the only UI button in the game).
	Resets StatSpeed / Level / Wins to their starting values and grants a
	permanent, stacking multiplier applied on top of Level-based WalkSpeed.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RebirthConfig = require(Shared.Config.RebirthConfig)

local LevelService = require(script.Parent.LevelService)

local RebirthService = {}

local function canRebirth(player: Player): boolean
	local wins = player:GetAttribute("Wins") or 0
	return wins >= RebirthConfig.WINS_REQUIRED
end

function RebirthService.TryRebirth(player: Player): (boolean, string?)
	if not canRebirth(player) then
		return false, "Not enough Wins"
	end

	local rebirths = (player:GetAttribute("Rebirths") or 0) + 1
	local multiplier = RebirthConfig.BASE_MULTIPLIER + (rebirths * RebirthConfig.MULTIPLIER_PER_REBIRTH)

	player:SetAttribute("Rebirths", rebirths)
	player:SetAttribute("RebirthMultiplier", multiplier)

	-- reset progression stats - multiplier and Rebirth count persist forever
	player:SetAttribute("StatSpeed", 0)
	player:SetAttribute("Level", 1)
	player:SetAttribute("Wins", 0)

	LevelService.ApplyWalkSpeed(player)

	return true
end

function RebirthService.Start()
	local remotes = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes")
	local rebirthEvent = remotes:WaitForChild("RebirthRequest")

	rebirthEvent.OnServerEvent:Connect(function(player)
		RebirthService.TryRebirth(player)
	end)
end

return RebirthService
