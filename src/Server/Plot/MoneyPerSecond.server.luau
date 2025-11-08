local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local GetRebirthIncomeBoost =
	require(ServerScriptService.Server.Rebirth.GetRebirthIncomeBoost)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlotComponent =
	require(ServerScriptService.Server.Player.Components.PlotComponent)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local World = require(ServerScriptService.Server.World)

task.spawn(function()
	while task.wait(1) do
		for player, comps in World.query { PlacedComponent, PlotComponent } do
			local placedComp = comps[PlacedComponent]
			local plotComp = comps[PlotComponent]

			for _, v in plotComp.plotSpots do
				if not v.placedId then continue end
				local entry = placedComp.lut[v.placedId]

				local goldBoost = 1
				if player:GetAttribute("GoldBoost") then
					goldBoost += 1
				end
				if player:GetAttribute("50PercentIncomeBoost") then
					goldBoost += 0.5
				end
				local friendsCount = player:GetAttribute("FriendsInServer")
				if friendsCount then
					goldBoost += 0.05 * friendsCount
				end

				goldBoost += GetRebirthIncomeBoost(player)

				entry.earned = math.round(
					(entry.earned or 0)
						+ Artifacts:GetValueFromArtifact(entry.meta)
							* goldBoost
							* 0.1
				)

				-- print("earned", v, entry.earned)
				PlotService.UpdateCollectUI(player, v)
			end
		end
	end
end)
