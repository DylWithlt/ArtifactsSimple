local ServerScriptService = game:GetService("ServerScriptService")

local BuffsComponent =
	require(ServerScriptService.Server.Player.Components.BuffsComponent)

return function(player: Player, buffName: string, duration: number)
	local buffs = BuffsComponent.get(player)
	if not buffs then return end

	buffs[buffName] = (buffs[buffName] or 0) + duration
	player:SetAttribute(buffName, buffs[buffName])
end
