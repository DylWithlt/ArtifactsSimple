local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local Shovels = require(ReplicatedStorage.Shared.Shovels)
return function(player)
	local data = ShovelComponent.get(player)
	if not data then return end

	return Shovels.Data[data.Equipped]
end
