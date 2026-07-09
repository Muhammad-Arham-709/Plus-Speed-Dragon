-- Server/init.server.lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Remotes = Shared:FindFirstChild("Remotes")
if not Remotes then
	Remotes = Instance.new("Folder")
	Remotes.Name = "Remotes"
	Remotes.Parent = Shared
end

local function ensureRemoteEvent(name: string): RemoteEvent
	local existing = Remotes:FindFirstChild(name)
	if existing then
		return existing :: RemoteEvent
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = Remotes
	return remote
end

ensureRemoteEvent("RebirthRequest")

-- Studio-only placeholder geometry so ObbyPlates/KillPlane/DragonPlates
-- exist immediately for testing. No-ops if Workspace.Obby already exists,
-- and never runs outside Studio. Safe to delete once real geometry exists.
require(script.DevTools.DevObbyBuilder).Build()

local Services = script.Services

require(Services.SpeedService).Start()
require(Services.WinsService).Start()
require(Services.RebirthService).Start()
require(Services.DragonService).Start()

print("[+1 Speed Dragon Evolve] server systems online")
