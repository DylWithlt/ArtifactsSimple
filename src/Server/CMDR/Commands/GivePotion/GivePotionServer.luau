local ServerScriptService = game:GetService("ServerScriptService")

return function(
	context,
	players: { Player },
	potionName: string,
	duration: number
)
	local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
	for _, player in players do
		GrantPotion(player, potionName, duration)
	end

	return "Successfully granted artifact to players."
end
