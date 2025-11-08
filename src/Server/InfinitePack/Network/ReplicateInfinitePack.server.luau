local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InfinitePackComponent =
	require(ServerScriptService.Server.Player.Components.InfinitePackComponent)
local InfinitePackUpdated =
	require(ServerScriptService.Server.InfinitePack.Signals.InfinitePackUpdated)
local Net = require(ReplicatedStorage.Packages.Net)
local UpdateInfinitePack =
	require(ServerScriptService.Server.InfinitePack.UpdateInfinitePack)

local ReplicateInfinitePackRE = Net:RemoteEvent("ReplicateInfinitePack")

local function upd(player)
	local infinitePack = InfinitePackComponent.get(player)
	if not infinitePack then return end

	UpdateInfinitePack(player)

	ReplicateInfinitePackRE:FireClient(player, infinitePack)
end

InfinitePackComponent.onAdded:Connect(upd)
InfinitePackUpdated:Connect(upd)
