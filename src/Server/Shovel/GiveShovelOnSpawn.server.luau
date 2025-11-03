local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GrantShovelTool =
	require(ServerScriptService.Server.Shovel.GrantShovelTool)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local Shovels = require(ReplicatedStorage.Shared.Shovels)

local function onCharacterAdded(player, character, shovelData)
	GrantShovelTool(player, shovelData.Equipped)
end

ShovelComponent.onAdded:Connect(function(player, shovelData)
	print("shovel component on added")
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character, shovelData)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character, shovelData)
	end
end)
