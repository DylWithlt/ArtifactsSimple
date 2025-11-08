local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactAddedToInventory = require(
	ServerScriptService.Server.Artifacts.Signals.ArtifactAddedToInventory
)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local AutoSellComponent =
	require(ServerScriptService.Server.Player.Components.AutoSellComponent)

local SellArtifact = require(ServerScriptService.Server.Merchant.SellArtifact)

ArtifactAddedToInventory:Connect(function(player, entry)
	if not player:GetAttribute("AutoSell") then return end

	local autoSell = AutoSellComponent.get(player)
	if not autoSell then return end

	-- local inventory = InventoryComponent.get(player)
	-- if not inventory then return end

	-- local item = inventory.items[id]

	local artifactData = Artifacts.Data[entry.meta.Name]
	if not artifactData then return end

	if
		autoSell.enabledRarities[artifactData.Rarity]
		and Artifacts:GetValueFromArtifact(entry.meta) > autoSell.minValue
	then
		SellArtifact(player, entry.ID)
	end
end)
