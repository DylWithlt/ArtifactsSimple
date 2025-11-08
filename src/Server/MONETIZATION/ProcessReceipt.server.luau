local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)
local requireDescendants = require(ReplicatedStorage.Vendor.requireDescendants)

requireDescendants(ServerScriptService.Server.MONETIZATION.ProductProcessors)

MarketplaceService.ProcessReceipt = function(
	receiptInfo
): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end

	local processor: (player: Player) -> boolean =
		ProductProcessorRegistry.registry[`{receiptInfo.ProductId}`]
	if not processor then
		warn("no product processor for id", receiptInfo.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local succ, res = pcall(function()
		return processor(player)
	end)
	if not succ then
		warn("product purchase failed", res)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not res then
		warn("no res for processor", `{receiptInfo.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	return Enum.ProductPurchaseDecision.PurchaseGranted
end
