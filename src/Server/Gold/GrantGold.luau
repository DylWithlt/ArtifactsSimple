local ServerScriptService = game:GetService("ServerScriptService")

local GoldAdded = require(ServerScriptService.Server.Gold.GoldAdded)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)

return function(player: Player, amount: number)
	local gold = GoldComponent.get(player)
	if not gold then return end

	gold.Amount += amount

	GoldAdded:Fire(player, amount)
end
