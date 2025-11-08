local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPack = game:GetService("StarterPack")

local Net = require(ReplicatedStorage.Packages.Net)
local StarterPackComponent =
	require(ServerScriptService.Server.Player.Components.StarterPackComponent)
local StarterPackUpdated =
	require(ServerScriptService.Server.StarterPack.Signals.StarterPackUpdated)

local UpdateStarterPackRE = Net:RemoteEvent("UpdateStarterPack")

local function upd(player)
	local comp = StarterPackComponent.get(player)
	if not comp then return end

	UpdateStarterPackRE:FireClient(player, comp)
end

StarterPackComponent.onAdded:Connect(upd)
StarterPackUpdated:Connect(upd)
