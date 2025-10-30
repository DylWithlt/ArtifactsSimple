local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DiggingService =
	require(ServerScriptService.Server.Digging.DiggingService)
local Net = require(ReplicatedStorage.Packages.Net)

local EndDigRE = Net:RemoteEvent("EndDig")

EndDigRE.OnServerEvent:Connect(function(player, success: boolean?)
	DiggingService.EndDig(player, success)
end)
