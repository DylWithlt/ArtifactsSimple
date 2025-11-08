local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local NotificationRE = Net:RemoteEvent("Notification")

NotifyPlayer:Connect(function(player, config)
	NotificationRE:FireClient(player, config)
end)
