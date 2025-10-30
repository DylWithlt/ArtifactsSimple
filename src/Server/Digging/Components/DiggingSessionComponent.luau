local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local World = require(ServerScriptService.Server.World)

local DiggingSessionComponent = {}

function DiggingSessionComponent:add(player, artifactData)
	local comp = {}

	comp.jan = Janitor.new()
	comp.artifactData = artifactData

	return comp
end

function DiggingSessionComponent:removed(player, comp: unknown)
	comp.jan:Destroy()
end

return World.factory(InjectLifecycleSignals(DiggingSessionComponent))
