local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local ProfileComponent =
	require(ServerScriptService.Server.Player.Components.ProfileComponent)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local World = require(ServerScriptService.Server.World)
local requireDescendants = require(ReplicatedStorage.Vendor.requireDescendants)

requireDescendants(ServerScriptService.Server.Player.Components)

local function playerAdded(player)
	ProfileComponent.add(player)
	GoldComponent.add(player)
	InventoryComponent.add(player)
	PlacedComponent.add(player)
	PlotService.AllocatePlot(player)
	ShovelComponent.add(player)
end

Players.PlayerRemoving:Connect(function(player)
	World.kill(player)
end)

Players.PlayerAdded:Connect(playerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(playerAdded, player)
end
