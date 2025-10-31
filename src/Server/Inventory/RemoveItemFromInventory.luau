local ServerScriptService = game:GetService("ServerScriptService")

local DestroyToolWithId =
	require(ServerScriptService.Server.Inventory.DestroyToolWithId)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

return function(player: Player, id)
	local inventory = InventoryComponent.get(player)
	if not inventory then return end

	local entry = inventory.items[id]
	if not entry then return end

	local typeIndex = inventory.typeIndex[entry.Type]
	repeat
		local idx = table.find(typeIndex, id)
		if idx then table.remove(typeIndex, idx) end
	until not idx

	inventory.items[id] = nil

	DestroyToolWithId(player, id)

	return entry
end
