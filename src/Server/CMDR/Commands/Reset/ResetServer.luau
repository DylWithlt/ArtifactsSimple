local ServerScriptService = game:GetService("ServerScriptService")

local DoRebirth = require(ServerScriptService.Server.Rebirth.DoRebirth)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)

return function(context, players, artifactName: string, amount: number)
	for _, player in players do
		local profile = ProfileComponent.get(player)
		table.clear(profile.Data)
		player:Kick("Reset Data")
	end

	return "Successfully did reset players."
end
