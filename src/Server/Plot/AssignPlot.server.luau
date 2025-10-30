local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)

local PlotAssignedRE = Net:RemoteEvent("PlotAssigned")

PlotComponent.onAdded:Connect(function(player, comp)
	PlotAssignedRE:FireClient(player, comp.plotBaseModel)
end)
