local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGenServer =
	require(ServerScriptService.Server.Artifacts.ArtifactGenServer)

return function(context, players, artifact)
	for _, player in players do
		ArtifactGenServer.ForceArtifact(player, artifact)
	end

	return "Successfully added gold for players."
end
