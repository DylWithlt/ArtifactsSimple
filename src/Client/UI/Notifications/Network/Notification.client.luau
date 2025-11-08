local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.NotifyPlayer
)

local NotificationRE = Net:RemoteEvent("Notification")

NotificationRE.OnClientEvent:Connect(function(config)
	NotifyPlayer(config)
end)
