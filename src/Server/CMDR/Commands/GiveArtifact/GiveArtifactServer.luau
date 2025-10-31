local ServerScriptService = game:GetService("ServerScriptService")

return function(context, players, artifactName: string, amount: number)
	local ArtifactGen =
		require(ServerScriptService.Server.Artifacts.ArtifactGen)
	local GrantArtifact =
		require(ServerScriptService.Server.Artifacts.GrantArtifact)
	for _, player in players do
		for i = 1, amount do
			local artifactInfo = ArtifactGen.GenerateArtifact {
				forcedArtifact = artifactName,
			}
			-- local artifactInfo = {
			-- 	Name = artifactBase.Name,
			-- 	Modifier = modifier,
			-- 	Condition = Condition,
			-- 	Variant = ArtifactGen.getVariant(artifactBase),
			-- 	ID = HttpService:GenerateGUID(),
			-- 	Secondary = {},
			-- 	Multiplier = multiplier,
			-- 	Player = player,
			-- 	Endurance = endurance,
			-- }
			GrantArtifact(player, artifactInfo, false)
		end
	end

	return "Successfully granted artifact to players."
end
