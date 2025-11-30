local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimedChangedSignal = require(
	ServerScriptService.Server.DailyRewards.Signals.ClaimedChangedSignal
)
local DailyRewards =
	require(ServerScriptService.Server.DailyRewards.DailyRewards)
local DailyRewardsComponent =
	require(ServerScriptService.Server.Player.Components.DailyRewardsComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)

local ClaimDailyRewardRE: RemoteEvent = Net:RemoteEvent("RemoteEvent")

ClaimDailyRewardRE.OnServerEvent:Connect(function(player, day)
	local dailyRewardComp = DailyRewardsComponent.get(player)
	if not dailyRewardComp then return end

	if dailyRewardComp.numDaysPlayed < day then
		NotifyPlayer:Fire(player, {
			Message = "Can't claim that yet.",
		})
		return
	end

	if dailyRewardComp.claimed[`{day}`] then
		NotifyPlayer:Fire(player, {
			Message = `You already claimed the reward for day {day}`,
		})
		return
	end

	local processor = DailyRewards[`{day}`]
	if processor then processor(player) end

	dailyRewardComp.claimed[`{day}`] = true
	ClaimedChangedSignal:Fire(player)
end)
