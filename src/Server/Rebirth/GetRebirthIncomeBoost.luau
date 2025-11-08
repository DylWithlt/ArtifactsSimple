local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RebirthComponent =
	require(ServerScriptService.Server.Player.Components.RebirthComponent)
local RebirthData = require(ReplicatedStorage.Shared.RebirthData)
return function(player)
	local rebirth = RebirthComponent.get(player)
	if not rebirth then return 0 end

	local total = 0

	for _, v in RebirthData.Data do
		if v.Tier > rebirth.rebirthLevel then break end

		for _, v in v.Rewards do
			if v.Type ~= "IncomeBoost" then continue end
			total += v.Amount
		end
	end

	return total
end
