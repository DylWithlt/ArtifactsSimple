local MarketplaceService = game:GetService("MarketplaceService")

MarketplaceService.PromptGamePassPurchaseFinished:Connect(
	function(player: Player, gamePassId, wasPurchased) end
)
