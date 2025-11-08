local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)
return function(player, id)
	local removed = RemoveItemFromInventory(player, id)
	if not removed then
		warn("failed to sell item with id", id)
		return
	end
	local value = Artifacts:GetValueFromArtifact(removed.meta)
	GrantGold(player, value)
end
