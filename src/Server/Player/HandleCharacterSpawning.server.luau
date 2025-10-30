local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)

local function onCharacterAdded(player, character, _spawn)
	character:PivotTo(_spawn:GetPivot() + Vector3.yAxis * 2.5)

	local hum = character:WaitForChild("Humanoid")
	hum.Died:Connect(function()
		player:LoadCharacter()
	end)
end

PlotComponent.onAdded:Connect(function(player, comp)
	local _spawn = comp.plotBaseModel:FindFirstChild("Spawn")
	if not _spawn then return end

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character, _spawn)
	end)

	player:LoadCharacter()
end)
