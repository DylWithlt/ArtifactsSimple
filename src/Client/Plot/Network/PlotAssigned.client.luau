local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)

local PlotAssignedRE = Net:RemoteEvent("PlotAssigned")

PlotAssignedRE.OnClientEvent:Connect(function(plot)
	PlotInfo.plot = plot
end)
