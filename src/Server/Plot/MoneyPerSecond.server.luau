local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local PlacedComponent =
	require(ServerScriptService.Server.Player.Components.PlacedComponent)
local PlotService = require(ServerScriptService.Server.Plot.PlotService)
local World = require(ServerScriptService.Server.World)

task.spawn(function()
	while task.wait(1) do
		for player, comps in World.query { PlacedComponent } do
			local placedComp = comps[PlacedComponent]
			if not placedComp.typeIndex.Artifact then continue end

			for _, v in placedComp.typeIndex.Artifact do
				local entry = placedComp.items[v]
				entry.earned = (entry.earned or 0)
					+ Artifacts:GetValueFromArtifact(
							entry.meta.Name,
							entry.meta.Modifier,
							entry.meta.Secondary,
							entry.meta.Condition,
							entry.meta.Variant,
							entry.meta.Multiplier
						)
						* 0.1
				entry.earned = math.round(entry.earned)

				-- print("earned", v, entry.earned)
				PlotService.UpdateCollectUI(
					player,
					entry.placedSpot,
					entry.earned
				)
			end
		end
	end
end)
