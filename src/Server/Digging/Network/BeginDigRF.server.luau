local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DiggingService =
	require(ServerScriptService.Server.Digging.DiggingService)
local Net = require(ReplicatedStorage.Packages.Net)

local BeginDigRF = Net:RemoteFunction("BeginDig")

function BeginDigRF.OnServerInvoke(player)
	return DiggingService.BeginDig(player)
end
