local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)

local PlotsService = {}

local plots: { Model } = {}
for _, v in CollectionService:GetTagged("PlotBase") do
	table.insert(plots, v)
end

local function GetFreePlot(player)
	while player do
		for _, v in plots do
			if v:GetAttribute("Owner") then continue end

			return v
		end
	end

	return nil
end

function PlotsService.AllocatePlot(player)
	local availablePlot = GetFreePlot(player)
	if not player then return end

	local plotComp = PlotComponent.add(player, availablePlot)
	availablePlot.PrimaryPart.Color = Color3.fromRGB(0, 255, 0)

	PlotsService.InitPlot(player, plotComp)
end

function PlotsService.InitPlot(player, plotComp)
	local plotModel =
		plotComp.jan:Add(ReplicatedStorage.Assets.Plots.Plot:Clone())
	plotModel:PivotTo(plotComp.plotBaseModel:GetPivot())
	plotComp.plotModel = plotModel
	plotModel.Parent = plotComp.plotBaseModel

	local artifactSpots = {}
	for _, v in plotModel:GetDescendants() do
		if v:HasTag("ArtifactSpot") then table.insert(artifactSpots, v) end
	end

	plotComp.artifactSpots = artifactSpots
end

return PlotsService
