local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local FormatDHMS = require(ReplicatedStorage.Shared.Modules.FormatDHMS)
local FormatDHMSColon =
	require(ReplicatedStorage.Shared.Modules.FormatDHMSColon)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local LeaderboardFactory =
	require(ServerScriptService.Server.Leaderboards.LeaderboardFactory)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)

LeaderboardFactory(
	"PlaytimeLeaderboard",
	"Playtime",
	function(player, datastore)
		local profile = PlaytimeRewards.get(player)
		if not profile then return end

		datastore:SetAsync(`{player.UserId}`, profile.timeInGame)
	end,
	FormatDHMS
)
