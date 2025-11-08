local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local AddLuck = require(ServerScriptService.Server.ServerLuck.AddLuck)
local GrantRandomPotion =
	require(ServerScriptService.Server.Potions.GrantRandomPotion)
local GrantShovel = require(ServerScriptService.Server.Shovel.GrantShovel)
local GrantSpin = require(ServerScriptService.Server.SpinWheel.GrantSpin)
local IncrementStarterPack =
	require(ServerScriptService.Server.StarterPack.IncrementStarterPack)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.fromName.StarterPack1.ProductId}`,
	function(player)
		GrantGold(player, 50_000)
		for i = 1, 2 do
			GrantRandomPotion(player, 15 * 60)
		end

		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Rare",
		}
		GrantArtifact(player, artifactInfo, false)
		IncrementStarterPack(player)
		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.StarterPack2.ProductId}`,
	function(player)
		GrantGold(player, 175_000)
		for i = 1, 2 do
			GrantRandomPotion(player, 15 * 60)
		end

		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Epic",
		}
		GrantArtifact(player, artifactInfo, false)

		GrantSpin(player)
		GrantShovel(player, "Copper")
		IncrementStarterPack(player)

		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.StarterPack3.ProductId}`,
	function(player)
		GrantGold(player, 300_000)
		local artifactInfo = ArtifactGen.GenerateArtifact {
			forcedRarity = "Legendary",
		}
		GrantArtifact(player, artifactInfo, false)
		AddLuck(2, 15 * 60)
		GrantSpin(player)
		IncrementStarterPack(player)

		return true
	end
)

return 0
