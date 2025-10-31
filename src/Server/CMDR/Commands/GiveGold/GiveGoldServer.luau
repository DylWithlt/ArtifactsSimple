local ServerScriptService = game:GetService("ServerScriptService")

return function(context, players, amount)
	local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
	for _, player in players do
		GrantGold(player, amount, "Server")
	end

	return "Successfully added gold for players."
end
