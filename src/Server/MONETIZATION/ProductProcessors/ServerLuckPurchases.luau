local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ServerScriptService.Server.Artifacts.ArtifactGen)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local AddLuck = require(ServerScriptService.Server.ServerLuck.AddLuck)
local GrantRandomPotion =
	require(ServerScriptService.Server.Potions.GrantRandomPotion)
local GrantShovel = require(ServerScriptService.Server.Shovel.GrantShovel)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.formName.ServerLuck1.ProductId}`,
	function(player)
		AddLuck(1, 15 * 60)
	end
)
ProductProcessorRegistry.register(
	`{Products.formName.ServerLuck2.ProductId}`,
	function(player)
		AddLuck(2, 15 * 60)
	end
)
ProductProcessorRegistry.register(
	`{Products.formName.ServerLuck3.ProductId}`,
	function(player)
		AddLuck(3, 30 * 60)
	end
)

return 0
