local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local ShovelPurchased =
	require(ServerScriptService.Server.Shovel.Signals.ShovelPurchased)

local ReplicateShovelDataRE = Net:RemoteEvent("ReplicateShovelDataRE")

local function replicate(player)
	local comp = ShovelComponent.get(player)
	if not comp then return end

	ReplicateShovelDataRE:FireClient(player, comp.Owned)
end

ShovelComponent.onAdded:Connect(replicate)
ShovelPurchased:Connect(replicate)
