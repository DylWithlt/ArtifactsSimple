local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local LeaderboardFactory =
	require(ServerScriptService.Server.Leaderboards.LeaderboardFactory)

LeaderboardFactory(
	"MostGoldLeaderboard",
	"MostGold",
	function(player, datastore)
		local profile = GoldComponent.get(player)
		if not profile then return end

		datastore:SetAsync(`{player.UserId}`, math.floor(profile.Amount))
	end,
	FormatNumber
)
