local ServerScriptService = game:GetService("ServerScriptService")

local GoldAdded = require(ServerScriptService.Server.Gold.GoldAdded)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local PlaySFXSignal = require(ServerScriptService.Server.SFX.PlaySFXSignal)

return function(player: Player, amount: number)
	local gold = GoldComponent.get(player)
	if not gold then return end

	gold.Amount = math.floor(gold.Amount + amount)

	if amount > 0 then PlaySFXSignal:Fire(player, "Money Gain") end

	GoldAdded:Fire(player, amount)
end
