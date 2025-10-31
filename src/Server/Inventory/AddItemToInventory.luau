local ServerScriptService = game:GetService("ServerScriptService")

local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

return function(player, data: { ID: string, Type: string })
	local inventory = InventoryComponent.get(player)
	if not inventory then return end

	inventory.items[data.ID] = data
	if not inventory.typeIndex[data.Type] then
		inventory.typeIndex[data.Type] = {}
	end
	table.insert(inventory.typeIndex[data.Type], data.ID)

	GrantArtifactTool(player, data)
end
