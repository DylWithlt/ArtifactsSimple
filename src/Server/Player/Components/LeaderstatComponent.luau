local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local LeaderstatsComponent = {}
local KEY = "Leaderstats"

function LeaderstatsComponent:add(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	return leaderstats
end

function LeaderstatsComponent:removeD(player, inst)
	if inst then inst:Destroy() end
end

return World.factory(InjectLifecycleSignals(LeaderstatsComponent))
