local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)

return function(player, artifactInfo, isDug: boolean?)
	local entry = {
		ID = HttpService:GenerateGUID(),
		Type = "Artifact",
		meta = artifactInfo,
	}
	AddItemToInventory(player, entry)
	GrantArtifactTool(player, entry)
end
