local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local FavoriteToolRE: RemoteEvent = Net:RemoteEvent("FavoriteTool")

FavoriteToolRE.OnServerEvent:Connect(function(player: Player, tool, val)
	-- validate tool
	if tool.Parent ~= player.Backpack then return end

	local id = tool:GetAttribute("ID")

	local inventory = InventoryComponent.get(player)
	local entry = inventory.items[id]
	entry.Favorited = val

	tool:SetAttribute("Favorited", val)
end)
