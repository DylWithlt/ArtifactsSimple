return function(player, id)
	for _, v in player.Backpack:GetChildren() do
		if v:GetAttribute("ID") == id then v:Destroy() end
	end

	local character = player.Character
	if not character then return end

	local tool = character:FindFirstChildWhichIsA("Tool")
	if not tool then return end

	if tool:GetAttribute("ID") == id then tool:Destroy() end
end
