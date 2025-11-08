local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DiggingService =
	require(ServerScriptService.Server.Digging.DiggingService)
local Net = require(ReplicatedStorage.Packages.Net)

local EndDigRF = Net:RemoteFunction("EndDig")

EndDigRF.OnServerInvoke = function(player, success: boolean?)
	return DiggingService.EndDig(player, success)
end
