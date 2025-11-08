local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local RebirthComponent = {}
local KEY = "Rebirth"
ProfileTemplate.register(KEY, {
	rebirthLevel = 0,
})

function RebirthComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]
	return data
end

return World.factory(InjectLifecycleSignals(RebirthComponent))
