local ServerScriptService = game:GetService("ServerScriptService")

local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

return function(player, data: { ID: string, Type: string })
	if not player then
		warn("no player given")
		return
	end
	if not data then
		warn("no data given")
		return
	end
	local inventory = InventoryComponent.get(player)
	if not inventory then
		warn("no inventory")
		return
	end

	inventory.items[data.ID] = data
	if not inventory.typeIndex[data.Type] then
		inventory.typeIndex[data.Type] = {}
	end
	table.insert(inventory.typeIndex[data.Type], data.ID)
end
