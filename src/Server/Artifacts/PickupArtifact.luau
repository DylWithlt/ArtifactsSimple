local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local ArtifactPickedUpSignal =
	require(ServerScriptService.Server.Artifacts.Signals.ArtifactPickedUpSignal)
local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local RemoveItemFromPlaced =
	require(ServerScriptService.Server.Plot.RemoveItemFromPlaced)

return function(player, slotName)
	local placed = PlacedComponent.get(player)
	if not placed then
		warn("no placed component for", player)
		return
	end

	-- print("picking up", slotName, placed)

	local toBeRemoved = {}
	for _, entry in placed.data.items do
		if entry.placedSpot == slotName then
			-- print("removing id...", entry.ID)
			table.insert(toBeRemoved, entry.ID)
		end
	end
	for _, v in toBeRemoved do
		local entry = RemoveItemFromPlaced(player, v)
		if not entry then
			warn("couldn't find entry with id", v)
			continue
		end
		AddItemToInventory(player, entry)
		GrantArtifactTool(player, entry)
	end
	ArtifactPickedUpSignal:Fire()

	-- print("finished picking up artifact.")
end
