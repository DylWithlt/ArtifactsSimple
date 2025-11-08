local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddConditionTexture =
	require(ReplicatedStorage.Shared.Artifacts.AddConditionTexture)
local ArtifactPlacedSignal =
	require(ServerScriptService.Server.Plot.Signals.ArtifactPlacedSignal)
local ArtifactPrimaryModifiers =
	require(ReplicatedStorage.Shared.Artifacts.ArtifactPrimaryModifiers)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local EnableArtifactModifier =
	require(ReplicatedStorage.Shared.Artifacts.EnableArtifactModifier)
local FormatDHMS = require(ReplicatedStorage.Shared.Modules.FormatDHMS)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GetRebirthSlots =
	require(ServerScriptService.Server.Rebirth.GetRebirthSlots)
local GoldCollectedSignal =
	require(ServerScriptService.Server.Plot.Signals.GoldCollectedSignal)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local OfflineTimeTracker =
	require(ServerScriptService.Server.Player.Components.OfflineTimeTracker)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)

local PlotService = {}

local OFFLINE_GAINS_PERCENT = 0.5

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

	plotModel.Sign.PlotUserGUI.Holder.PlayerName.Text =
		`{player.DisplayName} (@{player.Name})'s Plot`

	plotComp.highestRoof = plotModel:FindFirstChild("Roof", true)

	local rebirthSlots = GetRebirthSlots(player)

	local artifactSpots = {}
	local maxSpots = 10 + rebirthSlots
	for i, v in plotModel:GetDescendants() do
		if v:HasTag("ArtifactSpot") then
			if #artifactSpots >= maxSpots then
				v:Destroy()
				continue
			end
			table.insert(artifactSpots, v)
		end
	end

	-- 10 default slots + rebirth slots - 1
	local floors = (10 + rebirthSlots - 1) // 10
	print("floors", floors)
	if floors > 0 then
		for i = 1, floors do
			local extraFloor = plotComp.jan:Add(
				ReplicatedStorage.Assets.Plots.PlotFloor:Clone()
			)
			extraFloor:PivotTo(plotComp.highestRoof:GetPivot())
			plotComp.highestRoof = extraFloor:FindFirstChild("Roof", true)

			for _, v in extraFloor:GetDescendants() do
				if v:HasTag("ArtifactSpot") then
					if #artifactSpots >= maxSpots then
						v:Destroy()
						continue
					end

					local slotNum = v:GetAttribute("SlotNum")
					if slotNum then
						v.Name = `ArtifactSpot{slotNum + i * 10}`
					end
					table.insert(artifactSpots, v)
				end
			end

			extraFloor.Parent = plotComp.plotBaseModel
		end
	end

	-- plotComp.artifactSpots = artifactSpots
	for _, v in artifactSpots do
		local jan = plotComp.jan:Add(Janitor.new())
		v:SetAttribute("Placeable", true)
		plotComp.plotSpots[v.Name] = {
			name = v.Name,
			model = v,
			jan = jan,
		}
	end

	local placed = PlacedComponent.get(player)
	if not placed then return end

	for _, entry in placed.data.items do
		if not entry then continue end
		if not entry.placedSpot then continue end

		local plotSpot = plotComp.plotSpots[entry.placedSpot]
		if not plotSpot then continue end

		local timeOffline = OfflineTimeTracker.get(player)
		if timeOffline and timeOffline.LastLogoutTime then
			local diff = math.min(
				24 * 60 * 60, -- one day maximum
				DateTime.now().UnixTimestamp - timeOffline.LastLogoutTime
			)
			if diff > 0 then
				if not entry.offline then
					entry.offline = { offlineEarned = 0, timeDiff = 0 }
				end
				entry.offline.offlineEarned += math.floor(
					(
						diff
						* math.floor(
							Artifacts:GetValueFromArtifact(entry.meta) * 0.1
						)
					) * OFFLINE_GAINS_PERCENT
				)
				entry.offline.timeDiff += diff
			end
		end

		PlotService.AddItemToSpot(player, entry.ID, plotSpot.model)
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

	PlotService.UpdateCollectUI(player, spotData)
end

function PlotService.CollectFromSpot(player, spotName)
	-- find plotspot

	local plot = PlotComponent.get(player)
	if not plot then return end
	local spot = plot.plotSpots[spotName]
	if not spot.placedId then return end

	local placed = PlacedComponent.get(player)
	if not placed then return end
	local entry = placed.lut[spot.placedId]
	if not entry then return end

	GrantGold(player, entry.earned or 0)
	entry.earned = 0

	if
		entry.offline
		and entry.offline.offlineEarned
		and entry.offline.offlineEarned >= 0
	then
		GrantGold(player, entry.offline.offlineEarned)
		entry.offline.offlineEarned = 0
		entry.offline.timeDiff = 0
	end

	PlotService.UpdateCollectUI(player, spot)

	GoldCollectedSignal:Fire(player)
end

function PlotService.AddItemToSpot(player, artifactId, artifactSpot)
	local plot = PlotComponent.get(player)
	if not plot then
		warn("no plot")
		return
	end

	local spot = plot.plotSpots[artifactSpot.Name]
	if not spot then
		warn("no slot", artifactSpot.Name)
		return
	end

	local placed = PlacedComponent.get(player)
	if not placed then
		warn("no placed")
		return
	end
	local data = placed.lut[artifactId]
	if not data then
		warn("no artifact in placed", artifactId)
		return
	end

	local artifactData = Artifacts.Data[data.meta.Name]
	if not artifactData then
		warn("no artifact data")
		return
	end

	spot.placedId = artifactId
	data.placedSpot = spot.name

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

	do -- visuals
		local pedestal = spot.jan:Add(
			ReplicatedStorage.Assets.Displays
				:FindFirstChild(artifactData.Pedestal or "Wooden Pedestal")
				:Clone()
		)

		pedestal:PivotTo(spot.model:GetPivot())
		local placementArea = pedestal:FindFirstChild("PedestalPlacementArea")
		if not placementArea then return end
		pedestal:ScaleTo(pedestal:GetScale() * math.max(1, data.meta.Size))
		pedestal.Parent = spot.model

		local newModel: Model? = Artifacts:GetModel(data.meta.Name)
		if not newModel then
			warn("no new model for", data.meta.Name)
			return
		end
		newModel = spot.jan:Add(newModel:Clone())

		newModel:ScaleTo(newModel:GetScale() * data.meta.Size)
		newModel:PivotTo(placementArea:GetPivot())

		EnableArtifactModifier(newModel, data.meta)
		AddConditionTexture(newModel, data.meta)

		newModel.Parent = spot.model

		local billboard =
			spot.jan:Add(ReplicatedStorage.Assets.UI.ArtifactBillboard:Clone())

		local modifier = data.meta.Modifier
		billboard.Frame.Modifiers.Text = if modifier
				and modifier == "None"
			then ""
			else modifier
		local modifierData = ArtifactPrimaryModifiers[modifier]
		if modifierData.Color then
			billboard.Frame.Modifiers.TextColor3 = modifierData.Color
		end

		billboard.Frame.ArtifactName.Text = Artifacts:getArtifactString {
			Name = data.meta.Name,
			Size = data.meta.Size,
			Condition = data.meta.Condition,
		}
		billboard.Frame.Rarity.Text = artifactData.Rarity

		local rarityData = Artifacts.Rarities[artifactData.Rarity]
		if rarityData.Gradient then
			billboard.Frame.Rarity.UIGradient.Color = rarityData.Gradient
		end

		local value = Artifacts:GetValueFromArtifact(data.meta)
		billboard.Frame.Value.Text = `{FormatNumber(value)} Gold`
		billboard.Frame.PerSecond.Text =
			`{FormatNumber(math.floor(value * 0.1))}/s`
		billboard.Parent = newModel.PrimaryPart
	end

	PlotService.InsertCollectUI(player, spot)
	spot.model:SetAttribute("Occupied", true)

	ArtifactPlacedSignal:Fire(player, spot)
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

function PlotService.UpdateCollectUI(player, spot)
	local placed = PlacedComponent.get(player)
	local spotModel = spot.model
	if not spotModel then
		warn("no spot model")
		return
	end

	local placedItem = placed.lut[spot.placedId]
	if not placedItem then return end

	local goldAmount = spotModel:FindFirstChild("GoldAmount", true)
	if goldAmount then
		goldAmount.Text = `{FormatNumber(placedItem.earned or 0) or "0"} Gold`
	end

	local offlineText = spotModel:FindFirstChild("OfflineText", true)
	if offlineText then
		local offline = placedItem.offline
		if offline and offline.offlineEarned > 0 then
			local offlineEarned = offline.offlineEarned
			local diff = offline.timeDiff

			if offlineText then
				offlineText.Text = `<font color="rgb(255,217,0)">{FormatNumber(
					offlineEarned
				)} Gold</font> Earned Offline <i><font color="rgb(75,75,75)">({FormatDHMS(
					diff
				)})</font></i>`
			end
		else
			offlineText.Visible = false
		end
	end
end

return PlotService
