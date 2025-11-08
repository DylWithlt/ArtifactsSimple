local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local AutoSellComponent = {}
local KEY = "AutoSell"
ProfileTemplate.register(KEY, {
	minValue = -1,
	enabledRarities = {},
})

function AutoSellComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	return profile.Data[KEY]
end

return World.factory(InjectLifecycleSignals(AutoSellComponent))
