local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local PickupArtifact =
	require(ServerScriptService.Server.Artifacts.PickupArtifact)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)

local PickupArtifactRE = Net:RemoteEvent("PickupArtifact")

PickupArtifactRE.OnServerEvent:Connect(function(player, artifactSpot)
	print("recv pickup artifact")
	PlotService.CollectFromSpot(player, artifactSpot.Name)
	PickupArtifact(player, artifactSpot.Name)
	PlotService.ClearSpot(player, artifactSpot.Name)
end)
