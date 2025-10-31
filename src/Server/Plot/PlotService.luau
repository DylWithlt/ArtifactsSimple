local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)

local PlotService = {}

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

function PlotService.AllocatePlot(player)
	local availablePlot = GetFreePlot(player)
	if not player then return end

	local plotComp = PlotComponent.add(player, availablePlot)

	PlotService.InitPlot(player, plotComp)
end

function PlotService.InitPlot(player, plotComp)
	local plotModel =
		plotComp.jan:Add(ReplicatedStorage.Assets.Plots.Plot:Clone())
	plotModel:PivotTo(plotComp.plotBaseModel:GetPivot())
	plotComp.plotModel = plotModel
	plotModel.Parent = plotComp.plotBaseModel

	local artifactSpots = {}
	for _, v in plotModel:GetDescendants() do
		if v:HasTag("ArtifactSpot") then table.insert(artifactSpots, v) end
	end

	-- plotComp.artifactSpots = artifactSpots
	for _, v in artifactSpots do
		local jan = Janitor.new()
		plotComp.plotSpots[v.Name] = {
			name = v.Name,
			model = v,
			jan = jan,
		}
	end

	local placed = PlacedComponent.get(player)
	if not placed then return end
	if placed.typeIndex.Artifact then
		for _, v in placed.typeIndex.Artifact do
			local entry = placed.items[v]
			if not entry.placedSpot then continue end

			local plotSpot = plotComp.plotSpots[entry.placedSpot]
			PlotService.AddItemToSpot(player, v, plotSpot)
		end
	end
end

function PlotService.InsertCollectUI(player, spotData)
	local spotModel = spotData.model
	if not spotModel then return end
	local claimPart = spotModel:FindFirstChild("ClaimPart")
	if not claimPart then
		warn("no claim part")
		return
	end

	local ui =
		spotData.jan:Add(ReplicatedStorage.Assets.UI.ClaimBillboard:Clone())
	ui.Parent = claimPart

	PlotService.UpdateCollectUI(player, spotData.name, 0)
end

function PlotService.CollectFromSpot(player, spotName)
	-- find plotspot

	local plot = PlotComponent.get(player)
	if not plot then return end
	local spot = plot.plotSpots[spotName]
	if not spot.placedId then return end

	local placed = PlacedComponent.get(player)
	if not placed then return end
	local entry = placed.items[spot.placedId]
	if not entry then return end

	GrantGold(player, entry.earned or 0)
	entry.earned = 0
	PlotService.UpdateCollectUI(player, spotName, 0)
end

function PlotService.AddItemToSpot(player, artifactId, artifactSpot)
	local plot = PlotComponent.get(player)
	if not plot then return end

	local spot = plot.plotSpots[artifactSpot.Name]
	if not spot then return end

	local placed = PlacedComponent.get(player)
	local data = placed.items[artifactId]

	spot.placedId = artifactId

	spot.jan:Add(
		spot.model.ClaimPart.Touched:Connect(function(part)
			local model = part:FindFirstAncestorWhichIsA("Model")
			if not model then return end
			local touchedPlayer = Players:GetPlayerFromCharacter(model)
			if not touchedPlayer then return end
			if touchedPlayer ~= player then return end

			PlotService.CollectFromSpot(player, spot.name)
		end),
		"Disconnect"
	)

	local newModel = Artifacts:GetModel(data.meta.Name)
	if not newModel then
		warn("no new model for", data.meta.Name)
		return
	end
	newModel = spot.jan:Add(newModel:Clone())
	newModel:PivotTo(spot.model:GetPivot())
	newModel.Parent = spot.model

	PlotService.InsertCollectUI(player, spot)
	spot.model:SetAttribute("Occupied", true)
end

function PlotService.ClearSpot(player, spotName)
	local plot = PlotComponent.get(player)
	if not plot then return end

	local spot = plot.plotSpots[spotName]
	if not spot then
		warn("no spot")
		return
	end

	spot.jan:Cleanup()
	spot.placedId = nil
	spot.model:SetAttribute("Occupied", nil)
end

function PlotService.UpdateCollectUI(player, spotName, earned)
	local plotComp = PlotComponent.get(player)
	if not plotComp then return end
	if not plotComp.plotModel then return end

	local spot = plotComp.plotSpots[spotName]
	if not spot then return end
	local spotModel = spot.model
	if not spotModel then return end
	local label = spotModel:FindFirstChild("AmountText", true)
	if not label then return end

	label.Text = FormatNumber(earned) or "0"
end

return PlotService
