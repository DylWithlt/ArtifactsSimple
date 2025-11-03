local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local OfflineTimeTracker = {}
local KEY = "Offline"
ProfileTemplate.register(KEY, {
	LastLogoutTime = nil,
})

function OfflineTimeTracker:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]
	return data
end

function OfflineTimeTracker:removed(player, data)
	data.LastLogoutTime = DateTime.now().UnixTimestamp
end

return World.factory(InjectLifecycleSignals(OfflineTimeTracker))
