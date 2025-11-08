local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local GoldAdded = require(ServerScriptService.Server.Gold.GoldAdded)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local GrantShovel = require(ServerScriptService.Server.Shovel.GrantShovel)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local PlaySFXSignal = require(ServerScriptService.Server.SFX.PlaySFXSignal)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local RebirthChanged =
	require(ServerScriptService.Server.Rebirth.Signals.RebirthChanged)
local RebirthComponent =
	require(ServerScriptService.Server.Player.Components.RebirthComponent)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)
local RemoveItemFromPlaced =
	require(ServerScriptService.Server.Plot.RemoveItemFromPlaced)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local map = require(ReplicatedStorage.Vendor.TableUtil.map)

return function(player: Player)
	-- wipe everything
	local gold = GoldComponent.get(player)
	gold.Amount = 0
	GoldAdded:Fire(player, 0)

	local plotComponent = PlotComponent.get(player)

	plotComponent.jan:Cleanup()
	plotComponent.plotSpots = {}

	local placedComp = PlacedComponent.get(player)
	table.clear(placedComp.data.items)
	placedComp.lut = {}

	local inventoryComp = InventoryComponent.get(player)
	local ids = map(inventoryComp.data.items, function(item)
		return item.ID
	end)
	for _, id in ids do
		RemoveItemFromInventory(player, id)
	end

	local shovels = ShovelComponent.get(player)
	shovels.Equipped = nil
	shovels.owned = {}
	GrantShovel(player, "Wooden")

	-- plotComponent.jan:Cleanup()
	local rebirthComp = RebirthComponent.get(player)
	rebirthComp.rebirthLevel += 1

	PlotService.InitPlot(player, plotComponent)
	RebirthChanged:Fire(player, rebirthComp.rebirthLevel)

	PlaySFXSignal:Fire(player, "Rebirth")
end
