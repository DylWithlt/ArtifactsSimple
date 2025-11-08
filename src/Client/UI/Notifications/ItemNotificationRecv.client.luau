local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ItemNotifications = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.ItemNotifications
)
local Net = require(ReplicatedStorage.Packages.Net)

local ItemNotificationRE = Net:RemoteEvent("ItemNotification")

type ItemNotificationMessage = {
	ItemName: string,
	Message: string,
	Duration: number,
	NewItem: boolean,
}

ItemNotificationRE.OnClientEvent:Connect(
	function(itemNotif: ItemNotificationMessage)
		ItemNotifications(itemNotif)
	end
)
