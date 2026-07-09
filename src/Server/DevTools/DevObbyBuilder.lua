--[[
	DevObbyBuilder

	STUDIO-ONLY placeholder geometry generator. Builds a minimal test rig
	(point-valued ObbyPlates, a KillPlane, three DragonPlates - each with a
	burst-capable particle emitter) directly in Workspace on server start.

	Safe to leave in the project: it checks RunService:IsStudio() and skips
	entirely if Workspace.Obby already exists, so it will never run in a
	published game and will never duplicate parts on repeated Play sessions.

	Delete this file (and its require() call in init.server.lua) once you've
	built real obby geometry and no longer need the placeholders.
]]

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local DevObbyBuilder = {}

local function createPlate(parent: Instance, name: string, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(8, 1, 8)
	part.Position = position
	part.Anchored = true
	part.CanCollide = true
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Parent = parent

	-- burst-only particle emitter, triggered on touch via PlateEffects.BurstParticles
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "TouchEffect"
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new(0.6)
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0 -- idle by default; effects call :Emit() for bursts
	emitter.Parent = part

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 120, 0, 40)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard

	return part
end

function DevObbyBuilder.Build()
	if not RunService:IsStudio() then
		return -- never run this in a published/live game
	end

	if Workspace:FindFirstChild("Obby") then
		return -- already built (or you're building the real thing) - don't touch it
	end

	local obby = Instance.new("Folder")
	obby.Name = "Obby"
	obby.Parent = Workspace

	-- ObbyPlates named by POINT VALUE - touch any of them any number of
	-- times to earn that many Wins each time
	local obbyPlates = Instance.new("Folder")
	obbyPlates.Name = "ObbyPlates"
	obbyPlates.Parent = obby

	createPlate(obbyPlates, "2", Vector3.new(0, 1, 20), Color3.fromRGB(70, 160, 255))
	createPlate(obbyPlates, "3", Vector3.new(0, 1, 40), Color3.fromRGB(70, 160, 255))
	createPlate(obbyPlates, "5", Vector3.new(0, 1, 60), Color3.fromRGB(70, 160, 255))

	-- wide low plane under the obby line that respawns the player on touch
	local killPlane = Instance.new("Part")
	killPlane.Name = "KillPlane"
	killPlane.Size = Vector3.new(300, 2, 300)
	killPlane.Position = Vector3.new(0, -25, 30)
	killPlane.Anchored = true
	killPlane.CanCollide = true
	killPlane.Color = Color3.fromRGB(255, 60, 60)
	killPlane.Transparency = 0.4
	killPlane.Material = Enum.Material.Neon
	killPlane.Parent = obby

	-- three DragonPlates off to the side, touch to rescale + boost DragonMultiplier
	local dragonPlates = Instance.new("Folder")
	dragonPlates.Name = "DragonPlates"
	dragonPlates.Parent = obby

	createPlate(dragonPlates, "ember", Vector3.new(25, 1, 20), Color3.fromRGB(255, 120, 40))
	createPlate(dragonPlates, "storm", Vector3.new(25, 1, 40), Color3.fromRGB(120, 180, 255))
	createPlate(dragonPlates, "voidwing", Vector3.new(25, 1, 60), Color3.fromRGB(150, 60, 255))

	print("[DevObbyBuilder] placeholder Obby geometry generated in Workspace (Studio only)")
end

return DevObbyBuilder