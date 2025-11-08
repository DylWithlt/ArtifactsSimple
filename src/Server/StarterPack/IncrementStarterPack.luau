local ServerScriptService = game:GetService("ServerScriptService")

local StarterPackComponent =
	require(ServerScriptService.Server.Player.Components.StarterPackComponent)
local StarterPackUpdated =
	require(ServerScriptService.Server.StarterPack.Signals.StarterPackUpdated)

return function(player)
	local starterPack = StarterPackComponent.get(player)
	if not starterPack then return end

	starterPack.highestTierPurchased += 1
	starterPack.expirationTime = DateTime.now().UnixTimestamp
		+ 10 * 60
		+ 5 * starterPack.highestTierPurchased * 60

	StarterPackUpdated:Fire(player, starterPack)
end
