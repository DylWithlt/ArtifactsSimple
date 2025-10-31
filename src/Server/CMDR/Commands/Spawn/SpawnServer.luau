local ServerScriptService = game:GetService("ServerScriptService")

return function(context, players, artifact)
	local ArtifactGen =
		require(ServerScriptService.Server.Artifacts.ArtifactGen)
	for _, player in players do
		ArtifactGen.ForceArtifact(player, artifact)
	end

	return "Successfully added gold for players."
end
