local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DigCounter =
	require(ServerScriptService.Server.Player.Components.DigCounter)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local LeaderboardFactory =
	require(ServerScriptService.Server.Leaderboards.LeaderboardFactory)

LeaderboardFactory(
	"DigCountLeaderboard",
	"DigCount",
	function(player, datastore)
		local profile = DigCounter.get(player)
		if not profile then return end

		datastore:SetAsync(`{player.UserId}`, profile.digs)
	end,
	FormatNumber
)
