local DEFAULT_RNG = Random.new()

-- values: array of items
-- weights: array of positive numbers (same length as values)
-- rng: optional Random instance (if omitted uses DEFAULT_RNG)
local function weightedRandom(values, weights, rng)
	rng = rng or DEFAULT_RNG
	assert(#values == #weights, "values and weights must be same length")

	-- compute total of positive weights only
	local total = 0
	for _, w in ipairs(weights) do
		if w > 0 then total = total + w end
	end

	if total <= 0 then
		-- nothing valid to pick; return first item (or nil, or error — choose behaviour you want)
		return values[1]
	end

	-- pick in [0, total)
	local pick = rng:NextNumber() * total
	local cursor = 0
	for i = 1, #weights do
		local w = weights[i]
		if w > 0 then
			cursor = cursor + w
			if pick < cursor then return values[i], i end
		end
	end

	-- fallback (shouldn't happen)
	return values[#values], #values
end

return weightedRandom
