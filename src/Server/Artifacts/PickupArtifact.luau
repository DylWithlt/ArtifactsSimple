local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local RemoveItemFromPlaced =
	require(ServerScriptService.Server.Plot.RemoveItemFromPlaced)

return function(player, slotName)
	local placed = PlacedComponent.get(player)
	if not placed then return end
	if not placed.typeIndex.Artifact then return end

	local toBeRemoved = {}
	for _, v in placed.typeIndex.Artifact do
		if placed.items[v].placedSpot == slotName then
			print("removing id...", v)
			table.insert(toBeRemoved, v)
		end
	end
	for _, v in toBeRemoved do
		local entry = RemoveItemFromPlaced(player, v)
		if not entry then
			warn("couldn't find entry with id", v)
			continue
		end
		AddItemToInventory(player, entry)
	end
end
