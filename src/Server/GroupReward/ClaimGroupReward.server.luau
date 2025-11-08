local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
local GrantRandomPotion =
	require(ServerScriptService.Server.Potions.GrantRandomPotion)
local GroupJoinReward =
	require(ServerScriptService.Server.Player.Components.GroupJoinReward)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)

CollectionTrack("DailyChestPrompt", function(inst: Instance)
	inst.ActionText = "Claim"
	inst.Triggered:Connect(function(player)
		if not player:IsInGroup(game.CreatorId) then
			NotifyPlayer:Fire(
				player,
				{ Message = "You're not in the group yet!" }
			)
			return
		end
		local groupClaimed = GroupJoinReward.get(player)
		if not groupClaimed then return end
		if groupClaimed.claimed then
			NotifyPlayer:Fire(
				player,
				{ Message = "You already claimed your prize!" }
			)
			return
		end
		groupClaimed.claimed = true

		GrantGold(player, 25_000)
		GrantRandomPotion(player, 15 * 60)
	end)
end)
