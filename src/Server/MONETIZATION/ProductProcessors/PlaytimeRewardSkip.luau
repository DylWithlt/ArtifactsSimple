local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimNextPlaytimeReward =
	require(ServerScriptService.Server.PlaytimeRewards.ClaimNextPlaytimeReward)
local ClaimReward =
	require(ServerScriptService.Server.PlaytimeRewards.ClaimReward)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local PlaytimeRewardsData =
	require(ReplicatedStorage.Shared.PlaytimeRewardsData)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local process = function(player)
	ClaimNextPlaytimeReward(player)
	return true
end

local packNames = {
	"Skip1",
	"Skip2",
	"Skip3",
	"Skip4",
	"Skip5",
}

for _, v in packNames do
	ProductProcessorRegistry.register(
		`{Products.fromName[v].ProductId}`,
		process
	)
end

ProductProcessorRegistry.register(
	`{Products.fromName["SkipAll"].ProductId}`,
	function(player)
		local playtimeRewards = PlaytimeRewards.get(player)
		if not playtimeRewards then return false end

		for _, v in PlaytimeRewardsData.Data do
			local key = `{v.TimeReqInSeconds}`
			if playtimeRewards.claimed[key] then continue end
			ClaimReward(player, key)
		end

		return true
	end
)

return 0
