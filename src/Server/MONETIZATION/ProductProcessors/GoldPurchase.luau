local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Gold = require(ReplicatedStorage.Shared.Gold)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local Products = require(ReplicatedStorage.Shared.Products.Products)
local function createGoldPurchase(nameId, id, amount)
	ProductProcessorRegistry.register(`{id}`, function(player)
		local goldComp = GoldComponent.get(player)
		if not goldComp then return false end

		local _goldReward = Gold.GetGoldPurchaseAmount(amount, goldComp.Amount)

		NotifyPlayer:Fire(player, {
			Message = `Purchased {FormatWithCommas(amount)} Gold`,
		})

		GrantGold(player, _goldReward)

		return true
	end)
end

local goldProducts = {
	Products.fromName.Gold1,
	Products.fromName.Gold2,
	Products.fromName.Gold3,
	Products.fromName.Gold4,
	Products.fromName.Gold5,
}

for _, v in goldProducts do
	createGoldPurchase(v.Name, v.ProductId, v.Amount)
end

return 0
