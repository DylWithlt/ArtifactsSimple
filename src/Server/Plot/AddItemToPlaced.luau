local ServerScriptService = game:GetService("ServerScriptService")

local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
return function(player, data, placedSpot)
	local placed = PlacedComponent.get(player)
	if not placed then return end
	if not placedSpot then return end

	data.placedSpot = placedSpot.Name
	data.earned = 0

	table.insert(placed.data.items, data)
	placed.lut[data.ID] = data

	return data
end
