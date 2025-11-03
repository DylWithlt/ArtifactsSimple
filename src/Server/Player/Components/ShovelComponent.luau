local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local ShovelComponent = {}
local KEY = "Shovels"
ProfileTemplate.register(KEY, {
	Equipped = "Wooden",
	Owned = { Wooden = true },
})

function ShovelComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	return profile.Data[KEY]
end

return World.factory(InjectLifecycleSignals(ShovelComponent))
