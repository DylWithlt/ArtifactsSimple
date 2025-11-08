local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Net = require(ReplicatedStorage.Packages.Net)
local ReceivedMessageRE = Net:RemoteEvent("ReceivedMessage")
ReceivedMessageRE.OnClientEvent:Connect(function(text)
	TextChatService.TextChannels.RBXGeneral:DisplaySystemMessage(text)
end)
