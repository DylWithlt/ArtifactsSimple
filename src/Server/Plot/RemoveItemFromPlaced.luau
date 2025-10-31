local ServerScriptService = game:GetService("ServerScriptService")

local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
return function(player, id)
	local placed = PlacedComponent.get(player)
	if not placed then return end

	local entry = placed.items[id]
	if not entry then return end
	entry.placedSpot = nil
	entry.earned = 0

	local typeIndex = placed.typeIndex[entry.Type]
	repeat
		local idx = table.find(typeIndex, id)
		if idx then table.remove(typeIndex, idx) end
	until not idx

	placed.items[id] = nil

	return entry
end
