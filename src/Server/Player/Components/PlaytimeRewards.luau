local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local PlaytimeRewards = {}
local KEY = "PlaytimeRewards"
ProfileTemplate.register(KEY, {
	loginTime = 0,
	timeInGame = 0,
	claimed = {},
})

function PlaytimeRewards:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]
	if DateTime.now().UnixTimestamp - data.loginTime > 6 * 60 * 60 then
		data.loginTime = DateTime.now().UnixTimestamp
		data.timeInGame = 0
		data.claimed = {}
	end
	return data
end

return World.factory(InjectLifecycleSignals(PlaytimeRewards))
