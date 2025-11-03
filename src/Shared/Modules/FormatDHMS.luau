return function(seconds: number)
	seconds = math.max(0, math.floor(seconds))

	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	local result = {}

	if days > 0 then table.insert(result, days .. "d") end
	if hours > 0 or days > 0 then table.insert(result, hours .. "h") end
	if minutes > 0 or hours > 0 or days > 0 then
		table.insert(result, minutes .. "m")
	end
	table.insert(result, secs .. "s")

	return table.concat(result, " ")
end
