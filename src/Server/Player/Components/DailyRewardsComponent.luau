local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local DailyRewardsComponent = {}
local KEY = "DailyRewards"
ProfileTemplate.register(KEY, {
	numDaysPlayed = 0,
	claimed = {},
})

function DailyRewardsComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]

	return data
end

return World.factory(InjectLifecycleSignals(DailyRewardsComponent))
