local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimReward =
	require(ServerScriptService.Server.PlaytimeRewards.ClaimReward)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local PlaytimeRewardsData =
	require(ReplicatedStorage.Shared.PlaytimeRewardsData)

local function getHighestUnclaimed(player)
	local playtimeRewards = PlaytimeRewards.get(player)
	if not playtimeRewards then return end
	for _, v in PlaytimeRewardsData.Data do
		local key = `{v.TimeReqInSeconds}`
		if playtimeRewards.claimed[key] then continue end
		return key
	end
	return nil
end

return function(player)
	local playtimeRewards = PlaytimeRewards.get(player)
	if not playtimeRewards then return end

	local highestUnclaimed = getHighestUnclaimed(player)

	ClaimReward(player, highestUnclaimed)
end
