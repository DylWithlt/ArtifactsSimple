local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local InventoryComponent =
	require(ServerScriptService.Server.Player.Components.InventoryComponent)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local Shovels = require(ReplicatedStorage.Shared.Shovels)

local function onCharacterAdded(player, character, inventoryData)
	local index = inventoryData.typeIndex.Artifacts
	if not index then return end

	for _, v in inventoryData.typeIndex.Artifacts do
		GrantArtifactTool(player, inventoryData.items[v])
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
