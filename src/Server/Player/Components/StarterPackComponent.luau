local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local StarterPackComponent = {}
local KEY = "StarterPack"
ProfileTemplate.register(KEY, {
	highestTierPurchased = 0,
	expirationTime = 0,
	new = true,
})

function StarterPackComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]
	if data.new then
		data.new = false
		data.expirationTime = DateTime.now().UnixTimestamp + 10 * 60
	end
	return data
end

return World.factory(InjectLifecycleSignals(StarterPackComponent))
