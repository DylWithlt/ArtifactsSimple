local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

return function(context, players, artifactName: string, amount: number)
	local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
	local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
	local GrantArtifact =
		require(ServerScriptService.Server.Artifacts.GrantArtifact)
	for _, player in players do
		for _, v in Artifacts.Data do
			local artifactInfo = ArtifactGen.GenerateArtifact {
				forcedArtifact = v.Name,
			}

			GrantArtifact(player, artifactInfo, false)
			task.wait()
		end
	end

	return "Successfully granted ALL artifacts to players."
end
