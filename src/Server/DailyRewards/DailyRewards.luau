local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
return {
	["1"] = {
		Reward = function(player)
			GrantPotion(player, "Luck")
		end,
	},
	["2"] = {
		Reward = function(player)
			local artifact = ArtifactGen.GenerateArtifact {
				forcedRarity = "Epic",
			}
			GrantArtifact(player, artifact)
		end,
	},
	["3"] = {
		Reward = function(player)
			GrantGold(player, 150_000)
		end,
	},
	["4"] = {
		Reward = function(player)
			GrantPotion(player, "AutoDig")
		end,
	},
	["5"] = {
		Reward = function(player)
			GrantGold(player, 300_000)
		end,
	},
}
