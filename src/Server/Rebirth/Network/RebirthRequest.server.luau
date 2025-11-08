local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local DoRebirth = require(ServerScriptService.Server.Rebirth.DoRebirth)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local RebirthComponent =
	require(ServerScriptService.Server.Player.Components.RebirthComponent)
local RebirthData = require(ReplicatedStorage.Shared.RebirthData)

local rebirthRequestRE = Net:RemoteEvent("RebirthRequest")

rebirthRequestRE.OnServerEvent:Connect(function(player)
	local rebirth = RebirthComponent.get(player)
	if rebirth.rebirthLevel + 1 > #RebirthData.Data then return end

	local rebirthData = RebirthData.Data[rebirth.rebirthLevel + 1]

	local gold = GoldComponent.get(player)
	if gold.Amount < rebirthData.GoldRequirement then
		NotifyPlayer:Fire(player, {
			Message = `You don't meet the requirements for this Rebirth!`,
		})
		return
	end

	NotifyPlayer:Fire(player, {
		Message = `Rebirth Unlocked!`,
	})
	DoRebirth(player)
end)
