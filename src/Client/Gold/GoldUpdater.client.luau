local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local GoldValue =
	require(StarterPlayer.StarterPlayerScripts.Client.Gold.GoldValue)
local Net = require(ReplicatedStorage.Packages.Net)
local UpdateGoldDisplayRE = Net:RemoteEvent("UpdateGoldDisplay")

UpdateGoldDisplayRE.OnClientEvent:Connect(function(amount)
	GoldValue:set(amount)
end)
