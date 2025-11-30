local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPack = game:GetService("StarterPack")

local AutoSellComponent =
	require(ServerScriptService.Server.Player.Components.AutoSellComponent)
local BuffsComponent =
	require(ServerScriptService.Server.Player.Components.BuffsComponent)
local CodesComponent =
	require(ServerScriptService.Server.Player.Components.CodesComponent)
local CodexComponent =
	require(ServerScriptService.Server.Player.Components.CodexComponent)
local DailyRewardsComponent =
	require(ServerScriptService.Server.Player.Components.DailyRewardsComponent)
local DigCounter =
	require(ServerScriptService.Server.Player.Components.DigCounter)
local DiscordComponent =
	require(ServerScriptService.Server.Player.Components.DiscordComponent)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local GroupJoinReward =
	require(ServerScriptService.Server.Player.Components.GroupJoinReward)
local InfinitePackComponent =
	require(ServerScriptService.Server.Player.Components.InfinitePackComponent)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local LeaderstatComponent =
	require(ServerScriptService.Server.Player.Components.LeaderstatComponent)
local OfflineTimeTracker =
	require(ServerScriptService.Server.Player.Components.OfflineTimeTracker)
local PassesComponent =
	require(ServerScriptService.Server.Player.Components.PassesComponent)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local RebirthComponent =
	require(ServerScriptService.Server.Player.Components.RebirthComponent)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local StarterPackComponent =
	require(ServerScriptService.Server.Player.Components.StarterPackComponent)
local TutorialComponent =
	require(ServerScriptService.Server.Player.Components.TutorialComponent)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)
local World = require(ServerScriptService.Server.World)
local requireDescendants = require(ReplicatedStorage.Vendor.requireDescendants)

requireDescendants(ServerScriptService.Server.Player.Components)

local function playerAdded(player)
	ProfileComponent.add(player)
	RebirthComponent.add(player)
	OfflineTimeTracker.add(player)
	GoldComponent.add(player)
	InventoryComponent.add(player)
	PlacedComponent.add(player)

	PlotService.AllocatePlot(player)

	ShovelComponent.add(player)
	BuffsComponent.add(player)
	PassesComponent.add(player)
	CodexComponent.add(player)
	InfinitePackComponent.add(player)
	WheelSpinComponent.add(player)
	PlaytimeRewards.add(player)
	DigCounter.add(player)
	TutorialComponent.add(player)
	LeaderstatComponent.add(player)
	DiscordComponent.add(player)
	AutoSellComponent.add(player)
	GroupJoinReward.add(player)
	StarterPackComponent.add(player)
	CodesComponent.add(player)
	DailyRewardsComponent.add(player)
end

Players.PlayerRemoving:Connect(function(player)
	World.kill(player)
end)

Players.PlayerAdded:Connect(playerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(playerAdded, player)
end
