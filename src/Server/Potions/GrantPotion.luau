local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local GrantPotionTool =
	require(ServerScriptService.Server.Potions.GrantPotionTool)
local Potions = require(ReplicatedStorage.Shared.Potions)
return function(player: Player, potionName: string, durationInSeconds: number?)
	durationInSeconds = durationInSeconds or 15 * 60

	local potionData = Potions.Lut[potionName]
	if not potionData then
		warn("no potion with name", potionName, "is registered")
		return
	end

	local entry = {
		ID = HttpService:GenerateGUID(),
		Type = "Potion",
		meta = {
			potionName = potionName,
			durationInSeconds = durationInSeconds,
		},
	}

	AddItemToInventory(player, entry)
	GrantPotionTool(player, entry)
end
