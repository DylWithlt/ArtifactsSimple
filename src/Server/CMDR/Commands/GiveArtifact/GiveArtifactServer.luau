local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

return function(context, players, artifactName: string, amount: number)
	local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
	local GrantArtifact =
		require(ServerScriptService.Server.Artifacts.GrantArtifact)
	for _, player in players do
		for i = 1, amount do
			local artifactInfo = ArtifactGen.GenerateArtifact {
				forcedArtifact = artifactName,
			}
			GrantArtifact(player, artifactInfo, false)
		end
	end

	return "Successfully granted artifact to players."
end
