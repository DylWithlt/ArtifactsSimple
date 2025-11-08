local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local Products = require(ReplicatedStorage.Shared.Products.Products)

local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)

local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.fromName.LuckPotion.ProductId}`,
	function(player)
		GrantPotion(player, "Luck", 15 * 60)
		NotifyPlayer:Fire(player, {
			Message = `Purchased Luck Potion`,
		})
		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.IncomePotion.ProductId}`,
	function(player)
		NotifyPlayer:Fire(player, {
			Message = `Purchased Income Boost Potion`,
		})
		GrantPotion(player, "GoldBoost", 15 * 60)
		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.AutoDigPotion.ProductId}`,
	function(player)
		NotifyPlayer:Fire(player, {
			Message = `Purchased Auto Dig Potion`,
		})
		GrantPotion(player, "AutoDig", 15 * 60)
		return true
	end
)

return 0
