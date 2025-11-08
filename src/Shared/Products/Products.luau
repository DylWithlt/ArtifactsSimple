local MarketplaceService = game:GetService("MarketplaceService")
local Products = {}

Products.Data = {
	{
		Name = "StarterPack1",
		ProductId = 3449043139,
	},
	{
		Name = "StarterPack2",
		ProductId = 3449043454,
	},
	{
		Name = "StarterPack3",
		ProductId = 3449043277,
	},
	{
		Name = "Gold1",
		ProductId = 3449048515,
		Amount = 50_000,
	},
	{
		Name = "Gold2",
		ProductId = 3449048596,
		Amount = 150_000,
	},
	{
		Name = "Gold3",
		ProductId = 3449048690,
		Amount = 350_000,
	},
	{
		Name = "Gold4",
		ProductId = 3449049000,
		Amount = 750_000,
	},
	{
		Name = "Gold5",
		ProductId = 3449051269,
		Amount = 1_250_000,
	},
	{
		Name = "ServerLuck1",
		ProductId = 3449044119,
	},
	{
		Name = "ServerLuck2",
		ProductId = 3449044253,
	},
	{
		Name = "ServerLuck3",
		ProductId = 3449044385,
	},
	{
		Name = "ServerLuckTime1",
		ProductId = 3449044520,
	},
	{
		Name = "ServerLuckTime2",
		ProductId = 3449044632,
	},
	{
		Name = "LuckPotion",
		ProductId = 3449056399,
	},
	{
		Name = "IncomePotion",
		ProductId = 3449056570,
	},
	{
		Name = "AutoDigPotion",
		ProductId = 3449056642,
	},
	-- infinitepack
	{
		Name = "InfinitePack1",
		ProductId = 3449053216,
	},
	{
		Name = "InfinitePack2",
		ProductId = 3449053276,
	},
	{
		Name = "InfinitePack3",
		ProductId = 3449053380,
	},
	{
		Name = "InfinitePack4",
		ProductId = 3449053442,
	},
	{
		Name = "InfinitePack5",
		ProductId = 3449053524,
	},
	{
		Name = "InfinitePack6",
		ProductId = 3449053891,
	},
	{
		Name = "Spin",
		ProductId = 3449053018,
	},
	{
		Name = "Spin",
		ProductId = 3449053018,
	},
	-- Skips
	{
		Name = "Skip1",
		ProductId = 3449051985,
	},
	{
		Name = "Skip2",
		ProductId = 3449052059,
	},
	{
		Name = "Skip3",
		ProductId = 3449052114,
	},
	{
		Name = "Skip4",
		ProductId = 3449052287,
	},
	{
		Name = "Skip5",
		ProductId = 3449052415,
	},
	{
		Name = "SkipAll",
		ProductId = 3449052488,
	},
}

Products.fromName = {}

for _, v in Products.Data do
	Products.fromName[v.Name] = v
end

local costCache = {}
function Products:GetRobuxCostAsync(productId)
	local cached = costCache[productId]
	if cached then return cached end

	local retries = 0
	local succ, info
	repeat
		succ, info = pcall(function()
			return MarketplaceService:GetProductInfo(
				productId,
				Enum.InfoType.Product
			)
		end)
		retries += 1
		if not succ then task.wait(0.5 + 1.2 ^ retries) end
	until succ or retries > 3

	return info.PriceInRobux
end

return Products
