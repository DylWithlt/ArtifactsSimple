local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactPickedUpSignal =
	require(ServerScriptService.Server.Artifacts.Signals.ArtifactPickedUpSignal)
local ArtifactPlacedSignal =
	require(ServerScriptService.Server.Plot.Signals.ArtifactPlacedSignal)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GetPlotValue = require(ServerScriptService.Server.Plot.GetPlotValue)
local GoldAdded = require(ServerScriptService.Server.Gold.GoldAdded)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local LeaderstatComponent =
	require(ServerScriptService.Server.Player.Components.LeaderstatComponent)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)

LeaderstatComponent.onAdded:Connect(function(player, inst)
	local val = Instance.new("StringValue")
	val.Name = "Gold"
	val.Parent = inst

	local function upd(_player)
		if _player ~= player then return end

		local gold = GoldComponent.get(player)
		if not gold then return end
		val.Value = FormatNumber(gold.Amount)
	end

	GoldAdded:Connect(upd)
	upd(player)
end)

LeaderstatComponent.onAdded:Connect(function(player, inst)
	local val = Instance.new("StringValue")
	val.Name = "Plot Value"
	val.Parent = inst

	local function upd(_player)
		if _player ~= player then return end

		local gold = PlacedComponent.get(player)
		if not gold then return end

		local total = GetPlotValue(player) or 0
		val.Value = FormatNumber(total)
	end

	ArtifactPlacedSignal:Connect(upd)
	ArtifactPickedUpSignal:Connect(upd)
	upd(player)
end)
