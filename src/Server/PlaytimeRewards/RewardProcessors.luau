local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
local GrantRandomPotion =
	require(ServerScriptService.Server.Potions.GrantRandomPotion)
local GrantSpin = require(ServerScriptService.Server.SpinWheel.GrantSpin)
local PlaytimeRewardsData =
	require(ReplicatedStorage.Shared.PlaytimeRewardsData)

local Processors = {}

Processors[`{PlaytimeRewardsData.Data[1].TimeReqInSeconds}`] = function(player)
	local artifact = ArtifactGen.GenerateArtifact {
		forcedRarity = "Uncommon",
	}
	GrantArtifact(player, artifact)
end
Processors[`{PlaytimeRewardsData.Data[2].TimeReqInSeconds}`] = function(player)
	GrantGold(player, 5_000)
end
Processors[`{PlaytimeRewardsData.Data[3].TimeReqInSeconds}`] = function(player)
	GrantGold(player, 25_000)
end
Processors[`{PlaytimeRewardsData.Data[4].TimeReqInSeconds}`] = function(player)
	GrantRandomPotion(player, 15 * 60)
end
Processors[`{PlaytimeRewardsData.Data[5].TimeReqInSeconds}`] = function(player)
	local artifact = ArtifactGen.GenerateArtifact {
		forcedRarity = "Rare",
	}
	GrantArtifact(player, artifact)
end
Processors[`{PlaytimeRewardsData.Data[6].TimeReqInSeconds}`] = function(player)
	GrantRandomPotion(player, 15 * 60)
end
Processors[`{PlaytimeRewardsData.Data[7].TimeReqInSeconds}`] = function(player)
	GrantGold(player, 50_000)
end
Processors[`{PlaytimeRewardsData.Data[8].TimeReqInSeconds}`] = function(player)
	GrantSpin(player, 3)
end
Processors[`{PlaytimeRewardsData.Data[9].TimeReqInSeconds}`] = function(player)
	for i = 1, 3 do
		GrantRandomPotion(player, 15 * 60)
	end
end
Processors[`{PlaytimeRewardsData.Data[10].TimeReqInSeconds}`] = function(player)
	local artifact = ArtifactGen.GenerateArtifact {
		forcedRarity = "Epic",
	}
	GrantArtifact(player, artifact)
end
Processors[`{PlaytimeRewardsData.Data[11].TimeReqInSeconds}`] = function(player)
	local artifact = ArtifactGen.GenerateArtifact {
		forcedRarity = "Legendary",
	}
	GrantArtifact(player, artifact)
end
Processors[`{PlaytimeRewardsData.Data[12].TimeReqInSeconds}`] = function(player)
	GrantPotion(player, "AutoDig", 15 * 60)
end

return Processors
