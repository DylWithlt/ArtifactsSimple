local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimedChangedSignal = require(
	ServerScriptService.Server.DailyRewards.Signals.ClaimedChangedSignal
)
local DailyRewardsComponent =
	require(ServerScriptService.Server.Player.Components.DailyRewardsComponent)
local Net = require(ReplicatedStorage.Packages.Net)

local ReplicateDailyRewardClaimedRE =
	Net:RemoteEvent("ReplicateDailyRewardClaim")

local function upd(player)
	local dailyRewardComp = DailyRewardsComponent.get(player)
	if not dailyRewardComp then return end

	ReplicateDailyRewardClaimedRE:FireClient(player, dailyRewardComp.claimed)
end

DailyRewardsComponent.onAdded:Connect(upd)
ClaimedChangedSignal:Connect(upd)
