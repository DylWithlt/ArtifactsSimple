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
		{ 0.25, 18, 25, 0.5, 24.5, 27, 0.25 }
	)

	if chosen == 1 then
		local artifact = ArtifactGen.GenerateArtifact {
			forcedRarity = "Mythic",
		}
		GrantArtifact(player, artifact)
	elseif chosen == 2 then
		GrantPotion(player, "GoldBoost", 15 * 60)
	elseif chosen == 3 then
		local artifact = ArtifactGen.GenerateArtifact {
			forcedRarity = "Rare",
		}
		GrantArtifact(player, artifact)
	elseif chosen == 4 then
		GrantPotion(player, "AutoDig", 15 * 60)
	elseif chosen == 5 then
		GrantPotion(player, "Luck", 15 * 60)
	elseif chosen == 6 then
		GrantSpin(player, 2)
	end

	return chosen
end
