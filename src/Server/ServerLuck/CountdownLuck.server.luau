task.spawn(function()
	while task.wait(1) do
		local currentDuration = workspace:GetAttribute("LuckTimer")
		if not currentDuration or currentDuration and currentDuration <= 0 then
			workspace:SetAttribute("LuckLevel", 0)
			continue
		end

		if currentDuration then
			workspace:SetAttribute("LuckTimer", currentDuration - 1)
		end
	end
end)
