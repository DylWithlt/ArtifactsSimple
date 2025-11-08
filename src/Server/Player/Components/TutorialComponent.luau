local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local TutorialComponent = {}
local KEY = "Tutorial"
ProfileTemplate.register(KEY, {
	finished = false,
	step = 1,
})

function TutorialComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	return {
		data = profile.Data[KEY],
		jan = Janitor.new(),
	}
end

return World.factory(InjectLifecycleSignals(TutorialComponent))
