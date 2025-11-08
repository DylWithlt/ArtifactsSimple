local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGenServer =
	require(ServerScriptService.Server.Artifacts.ArtifactGenServer)
local GrantPass =
	require(ServerScriptService.Server.MONETIZATION.Gamepasses.GrantPass)

return function(context, players, pass)
	for _, player in players do
		GrantPass(player, pass)
	end

	return "Successfully added gold for players."
end
