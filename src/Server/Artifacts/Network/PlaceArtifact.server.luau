local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToPlaced = require(ServerScriptService.Server.Plot.AddItemToPlaced)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local PlaceArtifactRE = Net:RemoteEvent("PlaceArtifact")

PlaceArtifactRE.OnServerEvent:Connect(function(player, artifactId, artifactSpot)
	print("place item", artifactId, artifactSpot)
	local entry = RemoveItemFromInventory(player, artifactId)
	if entry then
		AddItemToPlaced(player, entry, artifactSpot)
		PlotService.AddItemToSpot(player, entry.ID, artifactSpot)
	end
end)
