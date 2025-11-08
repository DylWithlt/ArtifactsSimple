local ServerScriptService = game:GetService("ServerScriptService")

local DoRebirth = require(ServerScriptService.Server.Rebirth.DoRebirth)

return function(context, players, artifactName: string, amount: number)
	for _, player in players do
		DoRebirth(player)
	end

	return "Successfully did rebirth players."
end
