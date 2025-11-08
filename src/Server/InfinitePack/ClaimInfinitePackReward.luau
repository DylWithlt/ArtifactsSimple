local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddBuff = require(ServerScriptService.Server.Buffs.AddBuff)
local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GetInfinitePass =
	require(ReplicatedStorage.Shared.InfinitePass.GetInfinitePass)
local GrantArtifact =
	require(ServerScriptService.Server.Artifacts.GrantArtifact)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local InfinitePackComponent =
	require(ServerScriptService.Server.Player.Components.InfinitePackComponent)
local InfinitePackUpdated =
	require(ServerScriptService.Server.InfinitePack.Signals.InfinitePackUpdated)
local UpdateInfinitePack =
	require(ServerScriptService.Server.InfinitePack.UpdateInfinitePack)

return function(player, idx)
	local infPack = InfinitePackComponent.get(player)
	if not infPack then
		print("no inf pack")
		return
	end

	UpdateInfinitePack(player)

	if idx ~= infPack.index then
		warn("idx invalid", idx, infPack.index + 1)
		return
	end
	infPack.index += 1

	local reward = GetInfinitePass(idx)
	if reward.Type == "Gold" then
		GrantGold(player, reward.Amount)
	elseif reward.Type == "Artifact" then
		GrantArtifact(player, reward.meta)
	elseif reward.Type == "Buff" then
		AddBuff(player, reward.Buff, 15 * 60)
	end

	InfinitePackUpdated:Fire(player)
end
