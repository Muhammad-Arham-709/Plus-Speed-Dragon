--[[
	WinsService

	Listens for touches on numbered ObbyPlates and awards Wins in sequence.
	A KillPlane resets the player's current stage progress (not their total
	Wins) if they fall.

	Expected Workspace layout (build these parts yourself in Studio):
		Workspace
		└── Obby
		    ├── ObbyPlates
		    │   ├── 1   (BasePart, Name = "1")
		    │   ├── 2
		    │   └── 3 ...
		    └── KillPlane (BasePart)
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local WinsService = {}

-- tracks which ObbyPlate number each player is expected to hit next
local nextPlateIndex = {}

local function getPlayerFromPart(part: BasePart): Player?
	local character = part:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

local function onPlateTouched(plateNumber: number, hit: BasePart)
	local player = getPlayerFromPart(hit)
	if not player then
		return
	end

	local expected = nextPlateIndex[player] or 1
	if plateNumber ~= expected then
		-- touched a plate out of order (skipped ahead / backtracked) - ignore
		return
	end

	local wins = (player:GetAttribute("Wins") or 0) + 1
	player:SetAttribute("Wins", wins)
	nextPlateIndex[player] = expected + 1
end

local function onKillPlaneTouched(hit: BasePart)
	local player = getPlayerFromPart(hit)
	if not player then
		return
	end

	-- reset stage progress only - Wins already earned are permanent
	nextPlateIndex[player] = 1

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Health = 0 -- respawns the player at the obby start
	end
end

function WinsService.Start()
	Players.PlayerAdded:Connect(function(player)
		nextPlateIndex[player] = 1
		if player:GetAttribute("Wins") == nil then
			player:SetAttribute("Wins", 0)
		end
	end)

	local obby = Workspace:WaitForChild("Obby")

	local plates = obby:WaitForChild("ObbyPlates")
	for _, plate in ipairs(plates:GetChildren()) do
		local plateNumber = tonumber(plate.Name)
		if plateNumber then
			plate.Touched:Connect(function(hit)
				onPlateTouched(plateNumber, hit)
			end)
		end
	end

	local killPlane = obby:WaitForChild("KillPlane")
	killPlane.Touched:Connect(onKillPlaneTouched)
end

return WinsService
