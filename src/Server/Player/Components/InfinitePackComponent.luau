local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local InfinitePackComponent = {}
local KEY = "InfinitePack"
ProfileTemplate.register(KEY, {
	index = 1,
	day = DateTime.now().UnixTimestamp // (24 * 60 * 60),
})

function InfinitePackComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	return profile.Data[KEY]
end

return World.factory(InjectLifecycleSignals(InfinitePackComponent))
