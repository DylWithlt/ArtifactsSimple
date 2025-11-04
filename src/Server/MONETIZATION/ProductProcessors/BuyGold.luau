local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local Products = require(ReplicatedStorage.Shared.Products.Products)
local function createGoldPurchase(nameId, id, amount)
	ProductProcessorRegistry.register(`{id}`, function(player)
		local goldComp = GoldComponent.get(player)
		if not goldComp then return false end

		local tier = (goldComp.Amount // 50_000)
		local multi = 1 + (0.5 * tier)

		GrantGold(player, amount * multi)

		return true
	end)
end

local goldProducts = {
	{
		Name = "Gold1",
		ProductId = Products.fromName.Gold1.ProductId,
		Amount = 50_000,
	},
	{
		Name = "Gold2",
		ProductId = Products.fromName.Gold2.ProductId,
		Amount = 150_000,
	},
	{
		Name = "Gold3",
		ProductId = Products.fromName.Gold3.ProductId,
		Amount = 350_000,
	},
	{
		Name = "Gold4",
		ProductId = Products.fromName.Gold4.ProductId,
		Amount = 750_000,
	},
	{
		Name = "Gold5",
		ProductId = Products.fromName.Gold5.ProductId,
		Amount = 1_250_000,
	},
}

for _, v in goldProducts do
	createGoldPurchase(v.Name, v.ProductId, v.Amount)
end

return 0
