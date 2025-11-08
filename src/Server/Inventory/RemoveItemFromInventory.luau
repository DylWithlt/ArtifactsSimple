local ServerScriptService = game:GetService("ServerScriptService")

local DestroyToolWithId =
	require(ServerScriptService.Server.Inventory.DestroyToolWithId)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

return function(player: Player, id)
	local inventory = InventoryComponent.get(player)
	if not inventory then return end

	local entry = inventory.lut[id]
	if not entry then return end

	repeat
		local idx = table.find(inventory.data.items, entry)
		if idx then table.remove(inventory.data.items, idx) end
	until not idx

	inventory.lut[id] = nil

	DestroyToolWithId(player, id)

	return entry
end
