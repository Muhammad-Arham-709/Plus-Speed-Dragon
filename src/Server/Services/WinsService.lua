--[[
	WinsService

	ObbyPlates now award Wins equal to the NUMBER IN THEIR NAME every single
	time they're stepped on (e.g. a plate named "5" gives +5 Wins per touch),
	not just once and not in a required order. A short per-player-per-plate
	cooldown stops one touch from firing dozens of times while standing on
	the part (Touched fires repeatedly on contact).

	A KillPlane still resets the player back to the obby start on fall.

	Expected Workspace layout (build these parts yourself in Studio):
		Workspace
		└── Obby
		    ├── ObbyPlates
		    │   ├── 2   (BasePart, Name = "2" -> worth 2 Wins per touch)
		    │   ├── 3
		    │   └── 5 ...
		    └── KillPlane (BasePart)
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlateEffects = require(ReplicatedStorage.Shared.Effects.PlateEffects)

local WinsService = {}

local COOLDOWN_SECONDS = 0.75

-- recentlyAwarded[player][plateName] = true while that plate is on cooldown for that player
local recentlyAwarded = {}

local function getPlayerFromPart(part: BasePart): Player?
	local character = part:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

local function isOnCooldown(player: Player, plateName: string): boolean
	local playerTable = recentlyAwarded[player]
	return playerTable ~= nil and playerTable[plateName] == true
end

local function startCooldown(player: Player, plateName: string)
	recentlyAwarded[player] = recentlyAwarded[player] or {}
	recentlyAwarded[player][plateName] = true

	task.delay(COOLDOWN_SECONDS, function()
		local playerTable = recentlyAwarded[player]
		if playerTable then
			playerTable[plateName] = nil
		end
	end)
end

local function onPlateTouched(plate: BasePart, hit: BasePart)
	local player = getPlayerFromPart(hit)
	if not player then
		return
	end

	local plateName = plate.Name
	if isOnCooldown(player, plateName) then
		return
	end
	startCooldown(player, plateName)

	local points = tonumber(plateName) or 1
	local wins = (player:GetAttribute("Wins") or 0) + points
	player:SetAttribute("Wins", wins)

	PlateEffects.FlashPlate(plate)
	PlateEffects.BurstParticles(plate)
end

local function onKillPlaneTouched(hit: BasePart)
	local player = getPlayerFromPart(hit)
	if not player then
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Health = 0 -- respawns the player at the obby start
	end
end

function WinsService.Start()
	Players.PlayerAdded:Connect(function(player)
		if player:GetAttribute("Wins") == nil then
			player:SetAttribute("Wins", 0)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		recentlyAwarded[player] = nil
	end)

	local obby = Workspace:WaitForChild("Obby")

	local plates = obby:WaitForChild("ObbyPlates")
	for _, plate in ipairs(plates:GetChildren()) do
		if plate:IsA("BasePart") then
			plate.Touched:Connect(function(hit)
				onPlateTouched(plate, hit)
			end)
		end
	end

	local killPlane = obby:WaitForChild("KillPlane")
	killPlane.Touched:Connect(onKillPlaneTouched)
end

return WinsService