local ServerScriptService = game:GetService("ServerScriptService")

local GrantPass =
	require(ServerScriptService.Server.MONETIZATION.Gamepasses.GrantPass)
local PassesComponent =
	require(ServerScriptService.Server.Player.Components.PassesComponent)

PassesComponent.onAdded:Connect(function(player, comp)
	for _, v in comp do
		GrantPass(player, v)
	end
end)
