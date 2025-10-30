local function DeepCopy(array)
	if not array then
		return {}
	end

	local copy = {}
	for k, v in pairs(array) do
		copy[k] = (type(v) == "table") and DeepCopy(v) or v
	end

	return copy
end

return DeepCopy
