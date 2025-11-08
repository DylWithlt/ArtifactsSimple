local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AutoSellChangedSignal =
	require(ServerScriptService.Server.AutoSell.Signals.AutoSellChangedSignal)
local AutoSellComponent =
	require(ServerScriptService.Server.Player.Components.AutoSellComponent)
local Net = require(ReplicatedStorage.Packages.Net)

local AutoSellUpdateRE = Net:RemoteEvent("AutoSellUpdateRE")

local function upd(player)
	local autoSell = AutoSellComponent.get(player)
	if not autoSell then return end

	AutoSellUpdateRE:FireClient(player, autoSell)
end

AutoSellComponent.onAdded:Connect(upd)
AutoSellChangedSignal:Connect(upd)
