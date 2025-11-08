local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GetPlayerShovelData =
	require(ServerScriptService.Server.Shovel.GetPlayerShovelData)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local Shovels = require(ReplicatedStorage.Shared.Shovels)

local function findAndDestroyShovels(player)
	for _, v in player.Backpack:GetChildren() do
		if v:HasTag("DiggingTool") then v:Destroy() end
	end

	local character = player.Character
	if not character then return end

	local tool = character:FindFirstChildWhichIsA("Tool")
	if not tool then return end

	if tool:HasTag("DiggingTool") then tool:Destroy() end
end

return function(player)
	local shovelComp = ShovelComponent.get(player)

	findAndDestroyShovels(player)

	local tool = Shovels:GetTool(shovelComp.Equipped)
	if not tool then
		warn("no shovel found with name", shovelComp.Equipped)
		return
	end
	local shovelData = GetPlayerShovelData(player)

	tool = tool:Clone()
	tool:SetAttribute("Name", shovelComp.Equipped)
	tool:SetAttribute("DisplayName", shovelData.Name)
	tool:AddTag("DiggingTool")
	tool.Parent = player.Backpack
end
