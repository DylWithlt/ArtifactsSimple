local ServerScriptService = game:GetService("ServerScriptService")

local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
return function(player, data, placedSpot)
	local placed = PlacedComponent.get(player)
	if not placed then return end
	if not placedSpot then return end

	data.placedSpot = placedSpot.Name
	data.earned = 0

	placed.items[data.ID] = data
	if not placed.typeIndex[data.Type] then placed.typeIndex[data.Type] = {} end
	table.insert(placed.typeIndex[data.Type], data.ID)
	return data
end
