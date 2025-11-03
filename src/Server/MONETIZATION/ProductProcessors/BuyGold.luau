local ServerScriptService = game:GetService("ServerScriptService")

local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local function createGoldPurchase(nameId, id, amount)
	ProductProcessorRegistry.register(`{id}`, function(player)
		GrantGold(player, amount)

		return true
	end)
end

local goldProducts = {
	{
		Name = "Gold1",
		ProductId = 123,
		Amount = 50_000,
	},
	{
		Name = "Gold2",
		ProductId = 123,
		Amount = 150_000,
	},
	{
		Name = "Gold3",
		ProductId = 123,
		Amount = 350_000,
	},
	{
		Name = "Gold4",
		ProductId = 123,
		Amount = 750_000,
	},
	{
		Name = "Gold5",
		ProductId = 123,
		Amount = 1_250_000,
	},
}

for _, v in goldProducts do
	createGoldPurchase(v.Name, v.ProductId, v.Amount)
end

return 0
