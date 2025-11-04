local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ServerScriptService.Server.Artifacts.ArtifactGen)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local AddLuck = require(ServerScriptService.Server.ServerLuck.AddLuck)
local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
local GrantRandomPotion =
	require(ServerScriptService.Server.Potions.GrantRandomPotion)
local GrantShovel = require(ServerScriptService.Server.Shovel.GrantShovel)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.fromName.LuckPotion.ProductId}`,
	function(player)
		GrantPotion(player, "Luck", 15 * 60)
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.IncomePotion.ProductId}`,
	function(player)
		GrantPotion(player, "GoldBoost", 15 * 60)
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.FullAutoPotion.ProductId}`,
	function(player)
		GrantPotion(player, "FullAuto", 15 * 60)
	end
)

return 0
