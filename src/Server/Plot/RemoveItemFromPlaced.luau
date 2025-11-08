local ServerScriptService = game:GetService("ServerScriptService")

local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
return function(player, id)
	local placed = PlacedComponent.get(player)
	if not placed then return end

	local entry = placed.lut[id]
	if not entry then return end

	entry.placedSpot = nil
	entry.earned = 0

	repeat
		local idx = table.find(placed.data.items, entry)
		if idx then table.remove(placed.data.items, idx) end
	until not idx

	placed.lut[id] = nil

	return entry
end
