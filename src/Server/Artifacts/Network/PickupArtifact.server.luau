local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToPlaced = require(ServerScriptService.Server.Plot.AddItemToPlaced)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Net = require(ReplicatedStorage.Packages.Net)
local PickupArtifact =
	require(ServerScriptService.Server.Artifacts.PickupArtifact)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local PickupArtifactRE = Net:RemoteEvent("PickupArtifact")

PickupArtifactRE.OnServerEvent:Connect(function(player, artifactSpot)
	PickupArtifact(player, artifactSpot.Name)
	PlotService.ClearSpot(player, artifactSpot.Name)
end)
