--[[
	DragonService

	Physical DragonPlates act as a cosmetic + power shop on the side of the
	map. Touching one (once the player has enough Wins/Rebirths) rescales
	their character and permanently boosts DragonMultiplier. No menu, no
	death, no interruption - just touch and go.

	Expected Workspace layout:
		Workspace.Obby.DragonPlates.ember     (BasePart)
		Workspace.Obby.DragonPlates.storm     (BasePart)
		Workspace.Obby.DragonPlates.voidwing  (BasePart)

	Tune DRAGON_DEFS below to add/adjust dragons - no other code changes needed.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LevelService = require(script.Parent.LevelService)

local DragonService = {}

local DRAGON_DEFS = {
	ember = { winsRequired = 10, rebirthsRequired = 0, multiplierBonus = 0.15, scale = 1.1 },
	storm = { winsRequired = 25, rebirthsRequired = 1, multiplierBonus = 0.35, scale = 1.25 },
	voidwing = { winsRequired = 50, rebirthsRequired = 3, multiplierBonus = 0.75, scale = 1.5 },
}

local function getPlayerFromPart(part: BasePart): Player?
	local character = part:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

local function rescaleCharacter(character: Model, scale: number)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	humanoid.BodyDepthScale.Value = scale
	humanoid.BodyWidthScale.Value = scale
	humanoid.BodyHeightScale.Value = scale
	humanoid.HeadScale.Value = scale
end

local function onDragonPlateTouched(dragonName: string, hit: BasePart)
	local def = DRAGON_DEFS[dragonName]
	if not def then
		return
	end

	local player = getPlayerFromPart(hit)
	if not player then
		return
	end

	local wins = player:GetAttribute("Wins") or 0
	local rebirths = player:GetAttribute("Rebirths") or 0
	if wins < def.winsRequired or rebirths < def.rebirthsRequired then
		return -- not unlocked yet
	end

	local unlockedKey = "Dragon_" .. dragonName
	if player:GetAttribute(unlockedKey) then
		return -- already claimed, prevents re-touch stacking
	end
	player:SetAttribute(unlockedKey, true)

	local currentDragonMult = player:GetAttribute("DragonMultiplier") or 1
	player:SetAttribute("DragonMultiplier", currentDragonMult + def.multiplierBonus)

	local character = player.Character
	if character then
		rescaleCharacter(character, def.scale)
	end

	LevelService.ApplyWalkSpeed(player)
end

function DragonService.Start()
	local obby = Workspace:WaitForChild("Obby")
	local dragonPlates = obby:WaitForChild("DragonPlates")

	for _, plate in ipairs(dragonPlates:GetChildren()) do
		plate.Touched:Connect(function(hit)
			onDragonPlateTouched(plate.Name, hit)
		end)
	end
end

return DragonService
