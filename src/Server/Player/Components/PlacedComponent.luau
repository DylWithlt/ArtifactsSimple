local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local PlacedComponent = {}
local KEY = "Placed"
ProfileTemplate.register(KEY, {
	items = {},
})

function PlacedComponent:add(player: Player)
	local profile = ProfileComponent.get(player)

	local ret = {}
	ret.data = profile.Data[KEY]
	ret.lut = {}
	for _, v in ret.data.items do
		ret.lut[v.ID] = v
	end

	return ret
end

return World.factory(InjectLifecycleSignals(PlacedComponent))
