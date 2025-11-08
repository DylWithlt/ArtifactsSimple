local MarketplaceService = game:GetService("MarketplaceService")
local Passes = {}

Passes.Data = {
	{
		Name = "50PercentIncomeBoost",
		passId = 1576299775,
	},
	{
		Name = "MoreLuck",
		passId = 1574324791,
	},
	{
		Name = "AutoSell",
		passId = 1575403290,
	},
	{
		Name = "PermanentAutoDig",
		passId = 1572457221,
	},
	{
		Name = "VIP",
		passId = 1572338233,
	},
}

Passes.FromPassId = {}
Passes.FromName = {}

for _, v in Passes.Data do
	Passes.FromPassId[v.passId] = v
	Passes.FromName[v.Name] = v
end

local costCache = {}
function Passes:GetRobuxCostAsync(passId)
	local cached = costCache[passId]
	if cached then return cached end

	local retries = 0
	local succ, info
	repeat
		succ, info = pcall(function()
			return MarketplaceService:GetProductInfo(
				passId,
				Enum.InfoType.GamePass
			)
		end)
		retries += 1
		if not succ then task.wait(0.5 + 1.2 ^ retries) end
	until succ or retries > 3

	return info.PriceInRobux
end

return Passes
