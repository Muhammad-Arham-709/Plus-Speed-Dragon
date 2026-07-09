--[[
	Client bootstrap + debug HUD.

	Displays StatSpeed / Level / WalkSpeed / Wins / Rebirths / multipliers
	live in the corner of the screen. The displayed StatSpeed number is
	lerped toward the real attribute each frame so it reads as a smooth
	climb even if replication ticks aren't perfectly even.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes")
local rebirthEvent = remotes:WaitForChild("RebirthRequest")

-- === Build the HUD ===

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DebugHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "StatsFrame"
frame.Size = UDim2.new(0, 220, 0, 190)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BackgroundTransparency = 0.25
frame.BorderSizePixel = 0
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 2)
layout.Parent = frame

local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingTop = UDim.new(0, 8)
uiPadding.PaddingLeft = UDim.new(0, 10)
uiPadding.Parent = frame

local statOrder = { "StatSpeed", "Level", "WalkSpeed", "Wins", "Rebirths", "RebirthMultiplier", "DragonMultiplier" }
local statLabels = {}

for _, statName in ipairs(statOrder) do
	local label = Instance.new("TextLabel")
	label.Name = statName .. "Label"
	label.Size = UDim2.new(1, -10, 0, 22)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = statName .. ": 0"
	label.Parent = frame
	statLabels[statName] = label
end

local rebirthButton = Instance.new("TextButton")
rebirthButton.Name = "RebirthButton"
rebirthButton.Size = UDim2.new(1, -20, 0, 32)
rebirthButton.Position = UDim2.new(0, 10, 1, -40)
rebirthButton.BackgroundColor3 = Color3.fromRGB(150, 60, 255)
rebirthButton.Font = Enum.Font.GothamBold
rebirthButton.TextSize = 16
rebirthButton.TextColor3 = Color3.new(1, 1, 1)
rebirthButton.Text = "Rebirth"
rebirthButton.Parent = frame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 6)
buttonCorner.Parent = rebirthButton

rebirthButton.Activated:Connect(function()
	rebirthEvent:FireServer()
end)

-- === Keep it updated ===

local displayedStatSpeed = 0

local function refresh(dt: number)
	local targetStatSpeed = player:GetAttribute("StatSpeed") or 0
	displayedStatSpeed += (targetStatSpeed - displayedStatSpeed) * math.min(dt * 10, 1)

	statLabels.StatSpeed.Text = ("StatSpeed: %.1f"):format(displayedStatSpeed)
	statLabels.Level.Text = "Level: " .. tostring(player:GetAttribute("Level") or 1)
	statLabels.Wins.Text = "Wins: " .. tostring(player:GetAttribute("Wins") or 0)
	statLabels.Rebirths.Text = "Rebirths: " .. tostring(player:GetAttribute("Rebirths") or 0)
	statLabels.RebirthMultiplier.Text = ("RebirthMult: x%.2f"):format(player:GetAttribute("RebirthMultiplier") or 1)
	statLabels.DragonMultiplier.Text = ("DragonMult: x%.2f"):format(player:GetAttribute("DragonMultiplier") or 1)

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	statLabels.WalkSpeed.Text = ("WalkSpeed: %.1f"):format(humanoid and humanoid.WalkSpeed or 0)
end

RunService.Heartbeat:Connect(refresh)

print("[+1 Speed Dragon Evolve] client ready, debug HUD active")