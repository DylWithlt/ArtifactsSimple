local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local PlaytimeRewardClaimed = require(
	ServerScriptService.Server.PlaytimeRewards.Signal.PlaytimeRewardClaimed
)
local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)

local UpdatePlaytimeClaimedRE = Net:RemoteEvent("UpdatePlaytimeClaimed")

local function upd(player)
	local rewards = PlaytimeRewards.get(player)
	if not rewards then return end

	UpdatePlaytimeClaimedRE:FireClient(player, rewards.claimed)
end

PlaytimeRewardClaimed:Connect(upd)
PlaytimeRewards.onAdded:Connect(upd)
