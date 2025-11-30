local ServerScriptService = game:GetService("ServerScriptService")

local DailyRewardsComponent =
	require(ServerScriptService.Server.Player.Components.DailyRewardsComponent)
local World = require(ServerScriptService.Server.World)
task.spawn(function()
	while task.wait(1) do
		for player, comps in World.query { DailyRewardsComponent } do
			local dailyRewards = comps[DailyRewardsComponent]

			local now = DateTime.now().UnixTimestamp

			if
				not dailyRewards.nextRewardTime
				or now > dailyRewards.nextRewardTime
			then
				dailyRewards.numDaysPlayed += 1
				dailyRewards.nextRewardTime = now + 24 * 60 * 60
			end
			player:SetAttribute("DaysPlayed", dailyRewards.numDaysPlayed)
			player:SetAttribute("NextRewardTime", dailyRewards.nextRewardTime)
		end
	end
end)
