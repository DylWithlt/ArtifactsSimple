local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GrantPotionTool =
	require(ServerScriptService.Server.Potions.GrantPotionTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local PotionAppliers =
	require(ServerScriptService.Server.Potions.PotionAppliers)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local DrinkPotionRE = Net:RemoteEvent("DrinkPotion")

DrinkPotionRE.OnServerEvent:Connect(function(player: Player, inventoryId)
	local inventory = InventoryComponent.get(player)
	if not inventory then return end

	local item = inventory.items[inventoryId]
	if not item then
		warn("no item", inventoryId)
		return
	end
	if item.Type ~= "Potion" then
		warn("not potion")
		return
	end

	-- TODO: Grant potion effect.
	local potionApplier = PotionAppliers[item.meta.potionName]
	if potionApplier then potionApplier.apply(player, item.meta) end

	RemoveItemFromInventory(player, inventoryId)
end)
