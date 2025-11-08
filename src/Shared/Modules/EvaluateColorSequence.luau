return function(seq: ColorSequence, alpha: number): Color3
	local keypoints = seq.Keypoints

	if alpha <= 0 then
		return keypoints[1].Value
	end
	if alpha >= 1 then
		return keypoints[#keypoints].Value
	end

	for i = 1, #keypoints - 1 do
		local k1 = keypoints[i]
		local k2 = keypoints[i + 1]

		if alpha >= k1.Time and alpha <= k2.Time then
			local t = (alpha - k1.Time) / (k2.Time - k1.Time)
			return k1.Value:Lerp(k2.Value, t)
		end
	end

	return keypoints[#keypoints].Value
end
