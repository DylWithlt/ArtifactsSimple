local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local GrantPotionTool =
	require(ServerScriptService.Server.Potions.GrantPotionTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)

local function onCharacterAdded(player, character, inventoryData)
	local index = inventoryData.typeIndex.Potion
	if not index then return end

	for _, v in inventoryData.typeIndex.Potion do
		GrantPotionTool(player, inventoryData.items[v])
	end
end

InventoryComponent.onAdded:Connect(function(player, inventoryData)
	print("shovel component on added")
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character, inventoryData)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character, inventoryData)
	end
end)
