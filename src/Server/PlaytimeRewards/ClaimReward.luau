local ServerScriptService = game:GetService("ServerScriptService")

local PlaytimeRewardClaimed = require(
	ServerScriptService.Server.PlaytimeRewards.Signal.PlaytimeRewardClaimed
)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local RewardProcessors =
	require(ServerScriptService.Server.PlaytimeRewards.RewardProcessors)
return function(player, key)
	local playtimeRewards = PlaytimeRewards.get(player)
	if not playtimeRewards then return end

	local processor = RewardProcessors[key]
	if processor then processor(player) end

	playtimeRewards.claimed[key] = true
	PlaytimeRewardClaimed:Fire(player)
end
