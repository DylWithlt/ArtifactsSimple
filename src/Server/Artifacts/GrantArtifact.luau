local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
return function(player, artifactInfo, isDug: boolean?)
	local inventory = InventoryComponent.get(player)

	local entry = {
		ID = HttpService:GenerateGUID(),
		Type = "Artifact",
		meta = artifactInfo,
	}
	AddItemToInventory(player, entry)
	GrantArtifactTool(player, entry)
end
