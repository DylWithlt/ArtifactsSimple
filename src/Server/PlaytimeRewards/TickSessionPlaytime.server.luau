local ServerScriptService = game:GetService("ServerScriptService")

local PlaytimeRewards =
	require(ServerScriptService.Server.Player.Components.PlaytimeRewards)
local World = require(ServerScriptService.Server.World)

task.spawn(function()
	while task.wait(1) do
		for player, comps in World.query { PlaytimeRewards } do
			local comp = comps[PlaytimeRewards]
			comp.timeInGame += 1
			player:SetAttribute("TimeInGame", comp.timeInGame)
		end
	end
end)
