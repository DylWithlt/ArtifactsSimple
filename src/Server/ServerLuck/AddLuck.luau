return function(luckLevel: number, durationInSeconds: number)
	local currentLuckLevel = workspace:GetAttribute("LuckLevel")
	if
		not currentLuckLevel
		or currentLuckLevel and currentLuckLevel < luckLevel
	then
		workspace:SetAttribute("LuckLevel", luckLevel)
	end

	local currentDuration = workspace:GetAttribute("LuckTimer")
	workspace:SetAttribute(
		"LuckTimer",
		(currentDuration or 0) + durationInSeconds
	)
end
