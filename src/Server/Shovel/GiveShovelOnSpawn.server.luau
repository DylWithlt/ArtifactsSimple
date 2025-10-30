local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local Shovels = require(ReplicatedStorage.Shared.Shovels)

local function onCharacterAdded(player, character, shovelData)
	local tool = Shovels:GetTool(shovelData.Equipped)
	if not tool then
		warn("no shovel found with name", shovelData.Equipped)
		return
	end
	tool = tool:Clone()
	tool:AddTag("DiggingTool")
	tool.Parent = player.Backpack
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
