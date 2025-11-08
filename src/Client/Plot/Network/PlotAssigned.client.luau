local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)
local PlotSetSignal =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotSetSignal)

local PlotAssignedRE = Net:RemoteEvent("PlotAssigned")

PlotAssignedRE.OnClientEvent:Connect(function(plot)
	warn("recv plot assign")
	PlotInfo.plot = plot
	PlotSetSignal:Fire(plot)
end)
