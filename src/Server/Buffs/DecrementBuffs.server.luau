local ServerScriptService = game:GetService("ServerScriptService")

local BuffsComponent =
	require(ServerScriptService.Server.Player.Components.BuffsComponent)
local World = require(ServerScriptService.Server.World)

task.spawn(function()
	while task.wait(1) do
		for player, comps in World.query { BuffsComponent } do
			local buffComp = comps[BuffsComponent]

			for k, v in buffComp do
				if v <= 0 then
					player:SetAttribute(k, nil)
					continue
				end

				buffComp[k] -= 1
				player:SetAttribute(k, buffComp[k])
			end
		end
	end
end)
