local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimInfinitePackReward =
	require(ServerScriptService.Server.InfinitePack.ClaimInfinitePackReward)
local InfinitePackComponent =
	require(ServerScriptService.Server.Player.Components.InfinitePackComponent)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local process = function(player)
	local infPack = InfinitePackComponent.get(player)
	if not infPack then return false end
	ClaimInfinitePackReward(player, infPack.index)

	return true
end

local packNames = {
	"InfinitePack1",
	"InfinitePack2",
	"InfinitePack3",
	"InfinitePack4",
	"InfinitePack5",
	"InfinitePack6",
}

for _, v in packNames do
	ProductProcessorRegistry.register(
		`{Products.fromName[v].ProductId}`,
		process
	)
end

return 0
