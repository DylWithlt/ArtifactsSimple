local ServerScriptService = game:GetService("ServerScriptService")

local DigCounter =
	require(ServerScriptService.Server.Player.Components.DigCounter)
local DugArtifact =
	require(ServerScriptService.Server.Digging.Signals.DugArtifact)

DugArtifact:Connect(function(player)
	local digCounter = DigCounter.get(player)
	if not digCounter then return end
	digCounter.digs += 1
end)
