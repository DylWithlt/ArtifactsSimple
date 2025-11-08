local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local CodexComponent = {}
local KEY = "Codex"
ProfileTemplate.register(KEY, {})

function CodexComponent:add(player: Player)
	local profile = ProfileComponent.get(player)
	local data = profile.Data[KEY]
	return data
end

return World.factory(InjectLifecycleSignals(CodexComponent))
