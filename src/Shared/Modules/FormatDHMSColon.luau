return function(seconds: number, level: number?)
	level = level or 1
	seconds = math.max(0, math.floor(seconds))

	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local secs = seconds % 60

	local result: { number } = {}

	if days > 0 or level >= 3 then table.insert(result, days) end
	if hours > 0 or days > 0 or level >= 2 then table.insert(result, hours) end
	if minutes > 0 or hours > 0 or days > 0 or level >= 1 then
		table.insert(result, minutes)
	end
	table.insert(result, secs)

	local formatted: { string } = {}

	for _, v: number in result do
		table.insert(formatted, string.format("%02i", v))
	end

	return table.concat(formatted, ":")
end
