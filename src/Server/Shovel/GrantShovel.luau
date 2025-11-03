local ServerScriptService = game:GetService("ServerScriptService")

local GrantShovelTool =
	require(ServerScriptService.Server.Shovel.GrantShovelTool)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)

return function(player, shovelId)
	local shovelComp = ShovelComponent.get(player)
	if not shovelComp then return end

	shovelComp.Equipped = shovelId
	shovelComp.Owned[shovelId] = true

	GrantShovelTool(player, shovelId)
end
