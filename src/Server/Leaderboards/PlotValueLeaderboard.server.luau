local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GetPlotValue = require(ServerScriptService.Server.Plot.GetPlotValue)
local LeaderboardFactory =
	require(ServerScriptService.Server.Leaderboards.LeaderboardFactory)
LeaderboardFactory(
	"PlotValueLeaderboard",
	"PlotValue",
	function(player, datastore)
		local plotValue = GetPlotValue(player) or 0

		datastore:SetAsync(`{player.UserId}`, math.floor(plotValue))
	end,
	FormatNumber
)
