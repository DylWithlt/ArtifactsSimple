local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Net = require(ReplicatedStorage.Packages.Net)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local PlaceArtifactRE = Net:RemoteEvent("PlaceArtifact")

PlaceArtifactRE.OnServerEvent:Connect(function(player, artifactId, artifactSpot)
	print("place item", artifactId, artifactSpot)
	local entry = RemoveItemFromInventory(player, artifactId)

	artifactSpot:SetAttribute("Occupied", true)
end)
