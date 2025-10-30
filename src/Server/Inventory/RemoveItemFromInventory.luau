local ServerScriptService = game:GetService("ServerScriptService")

local DestroyToolWithId =
	require(ServerScriptService.Server.Inventory.DestroyToolWithId)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

return function(player, id)
	local inventory = InventoryComponent.get(player)
	if not inventory then return end

	local entry = inventory.items[id]
	if not entry then return end

	local idx = table.find(inventory.typeIndex[entry.Type], entry.Type)
	if idx then table.remove(inventory.typeIndex[entry.Type], idx) end
	inventory.items[id] = nil

	DestroyToolWithId(player, id)

	return entry
end
