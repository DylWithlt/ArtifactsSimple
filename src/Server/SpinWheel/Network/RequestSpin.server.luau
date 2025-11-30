local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local CheckDailySpin =
	require(ServerScriptService.Server.SpinWheel.CheckDailySpin)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
local GrantSpin = require(ServerScriptService.Server.SpinWheel.GrantSpin)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local SpinsUpdated =
	require(ServerScriptService.Server.SpinWheel.Signals.SpinsUpdated)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)
local weightedRandom = require(ReplicatedStorage.Vendor.weightedRandom)

local RequestSpinRF = Net:RemoteFunction("RequestSpin")

function RequestSpinRF.OnServerInvoke(player: Player)
	local wheelSpin = WheelSpinComponent.get(player)
	if not wheelSpin then return end

	CheckDailySpin(player)

	if wheelSpin.spins <= 0 then
		NotifyPlayer:Fire(player, {
			Message = "You don't have enough spins",
		})
		return
	end
	wheelSpin.spins -= 1
	SpinsUpdated:Fire(player)

	local chosen = weightedRandom(
		{ 1, 2, 3, 4, 5, 6 },
		{ 24.5, 25, 0.5, 18, 24.5, 0.25 }
	)

	if chosen == 1 then
		GrantPotion(player, "Luck")
	elseif chosen == 2 then
		GrantPotion(player, "GoldBoost")
	elseif chosen == 3 then
		local artifact = ArtifactGen.GenerateArtifact {
			forcedRarity = "Rare",
		}
		GrantArtifact(player, artifact)
	elseif chosen == 4 then
		GrantSpin(player, 2)
	elseif chosen == 5 then
		GrantPotion(player, "AutoDig")
	elseif chosen == 6 then
		local artifact = ArtifactGen.GenerateArtifact {
			forcedRarity = "Mythic",
		}
		GrantArtifact(player, artifact)
	end

	return chosen
end
