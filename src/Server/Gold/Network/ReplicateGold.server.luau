local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GoldAdded = require(ServerScriptService.Server.Gold.GoldAdded)
local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local Net = require(ReplicatedStorage.Packages.Net)

local UpdateGoldDisplayRE = Net:RemoteEvent("UpdateGoldDisplay")

local function upd(player)
	local gold = GoldComponent.get(player)
	if not gold then return end

	UpdateGoldDisplayRE:FireClient(player, gold.Amount)
end

GoldComponent.onAdded:Connect(upd)
GoldAdded:Connect(upd)
