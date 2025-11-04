task.spawn(function()
	while task.wait(1) do
		local currentDuration = workspace:GetAttribute("LuckTimer")
		if currentDuration <= 0 then
			workspace:SetAttribute("LuckLevel", 0)
			continue
		end

		workspace:GetAttribute("LuckTimer", currentDuration - 1)
	end
end)
