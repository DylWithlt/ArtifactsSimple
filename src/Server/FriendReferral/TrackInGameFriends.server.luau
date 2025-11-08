local Players = game:GetService("Players")

local function countFriendsInServer(player)
	local friendsInServer = 0
	local success, pages = pcall(function()
		return Players:GetFriendsAsync(player.UserId)
	end)

	if not success then
		warn("Failed to get friends for", player, pages)
		return
	end

	-- Gather all current players in a set for quick lookup
	local current = {}
	for _, p in ipairs(Players:GetPlayers()) do
		current[p.UserId] = true
	end

	-- Iterate through friend pages
	while true do
		for _, friendInfo in ipairs(pages:GetCurrentPage()) do
			if current[friendInfo.Id] then
				friendsInServer += 1
			end
		end

		if pages.IsFinished then break end
		pages:AdvanceToNextPageAsync()
	end

	player:SetAttribute("FriendsInServer", friendsInServer)
end

local function updateAllPlayers()
	for _, player in ipairs(Players:GetPlayers()) do
		countFriendsInServer(player)
	end
end

Players.PlayerAdded:Connect(function(player)
	countFriendsInServer(player)
	updateAllPlayers() -- update others since one friend may have joined
end)

Players.PlayerRemoving:Connect(function()
	updateAllPlayers() -- update counts when someone leaves
end)
