local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimReward =
	require(ServerScriptService.Server.PlaytimeRewards.ClaimReward)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaytimeRewardClaimed = require(
	ServerScriptService.Server.PlaytimeRewards.Signal.PlaytimeRewardClaimed
)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local PlaytimeRewardsData =
	require(ReplicatedStorage.Shared.PlaytimeRewardsData)

local ClaimPlaytimeRewardRE = Net:RemoteEvent("ClaimPlaytimeReward")

ClaimPlaytimeRewardRE.OnServerEvent:Connect(function(player, key)
	local cmp = PlaytimeRewards.get(player)
	if not cmp then return end
	if cmp.claimed[key] then return end

	local index = PlaytimeRewardsData.fromKey[key]
	if not index then return end
	if index.TimeReqInSeconds > cmp.timeInGame then return end

	ClaimReward(player, key)
end)
