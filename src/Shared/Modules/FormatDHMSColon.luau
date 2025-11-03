return function(seconds: number)
	seconds = math.max(0, math.floor(seconds))

	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	local result = {}

	if days > 0 then table.insert(result, days) end
	if hours > 0 or days > 0 then table.insert(result, hours) end
	if minutes > 0 or hours > 0 or days > 0 then
		table.insert(result, minutes)
	end
	table.insert(result, secs)

	return table.concat(result, ":")
end
