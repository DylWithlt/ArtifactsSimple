local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)
local SellArtifact = require(ServerScriptService.Server.Merchant.SellArtifact)

local SellInventoryRF = Net:RemoteFunction("SellInventory")

function SellInventoryRF.OnServerInvoke(player: Player)
	local character = player.Character
	if not character then return "You don't exist." end

	local inventory = InventoryComponent.get(player)

	local total = 0
	local toBeRemoved = {}
	for id, entry in inventory.data.items do
		if entry.Favorited then continue end
		if entry.Type ~= "Artifact" then continue end
		if entry.meta.Favorited then continue end

		total += Artifacts:GetValueFromArtifact(entry.meta)
		table.insert(toBeRemoved, entry.ID)
	end

	for _, v in toBeRemoved do
		SellArtifact(player, v)
	end

	return `Sold {#toBeRemoved} items for {FormatNumber(total)} Gold`
end
