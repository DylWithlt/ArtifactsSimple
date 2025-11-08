local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
return function(player)
	local profile = PlacedComponent.get(player)
	if not profile then return end

	local sum = 0
	for _, v in profile.data.items do
		if v.Type == "Artifact" then
			sum += Artifacts:GetValueFromArtifact(v.meta)
		end
	end

	return sum
end
