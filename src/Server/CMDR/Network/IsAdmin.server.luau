local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IsAdmin = require(ReplicatedStorage.Shared.Modules.IsAdmin)
local Net = require(ReplicatedStorage.Packages.Net)

local IsAdminRF: RemoteFunction = Net:RemoteFunction("IsAdmin")

IsAdminRF.OnServerInvoke = function(player)
	return IsAdmin(player)
end
