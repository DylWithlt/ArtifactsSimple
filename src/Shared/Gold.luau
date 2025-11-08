local Gold = {}

function Gold.GetGoldPurchaseAmount(goldAmount, currentGold)
	local tier = (currentGold // 50_000)
	local multi = 1 + (0.5 * tier)

	return goldAmount * multi
end

return Gold
