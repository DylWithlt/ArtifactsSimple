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
	`{Products.formName.StarterPack1.ProductId}`,
	function(player)
		GrantGold(player, 50_000)
		for i = 1, 2 do
			GrantRandomPotion(player, 15 * 60)
		end

		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Rare",
		}
		GrantArtifact(player, artifactInfo, false)
	end
)
ProductProcessorRegistry.register(
	`{Products.formName.StarterPack2.ProductId}`,
	function(player)
		GrantGold(player, 175_000)
		for i = 1, 2 do
			GrantRandomPotion(player, 15 * 60)
		end

		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Epic",
		}
		GrantArtifact(player, artifactInfo, false)

		-- TODO: Wheel Spins
		GrantShovel(player, "Copper")
	end
)
ProductProcessorRegistry.register(
	`{Products.formName.StarterPack3.ProductId}`,
	function(player)
		GrantGold(player, 300_000)
		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Legendary",
		}
		GrantArtifact(player, artifactInfo, false)
		AddLuck(2, 15 * 60)
		-- TODO: Wheel Spins
	end
)

return 0
