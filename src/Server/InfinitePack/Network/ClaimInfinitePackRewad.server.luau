local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ClaimInfinitePackReward =
	require(ServerScriptService.Server.InfinitePack.ClaimInfinitePackReward)
local Net = require(ReplicatedStorage.Packages.Net)

local ClaimInfinitePackRE = Net:RemoteEvent("ClaimInfinitePack")

ClaimInfinitePackRE.OnServerEvent:Connect(function(player, idx)
	print("claim pack")
	local patternIdx = (idx - 1) % 6
	if patternIdx == 1 or patternIdx == 5 then
		warn(
			"robux purchases can only be claimed through purchasing the product"
		)
		return
	end
	ClaimInfinitePackReward(player, idx)
end)
