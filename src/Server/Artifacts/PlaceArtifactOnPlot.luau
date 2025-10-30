local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)
return function(player, entry)
	local plot = PlotComponent.get(player)
	if not plot then return end

	local artifactSpot = entry.artifactSpot
	if not artifactSpot then return end
	local spot = plot.plotModel:FindFirstChild(artifactSpot, true)

	local newModel = Artifacts:GetModel(entry.meta.Name)
	newModel = newModel:Clone()
	newModel:PivotTo(spot:GetPivot())
	newModel.Parent = spot
end
