--[[
	Client bootstrap.

	StatSpeed / Level / Wins / Rebirths are all server-authoritative and read
	via player Attributes, which replicate to the client automatically - so
	this script only needs to wire up the single Rebirth button once it exists
	in your UI.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes")
local rebirthEvent = remotes:WaitForChild("RebirthRequest")

-- TODO: hook this up to your actual Rebirth GUI button, e.g.
-- local rebirthButton = player.PlayerGui:WaitForChild("RebirthGui").RebirthButton
-- rebirthButton.Activated:Connect(function()
-- 	rebirthEvent:FireServer()
-- end)

print("[+1 Speed Dragon Evolve] client ready")
