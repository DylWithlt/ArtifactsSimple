local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)
local PlotSetSignal =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotSetSignal)

local scope = Fusion.scoped(Fusion)

local function trackPlot(plot)
	local artifactSpots = {}
	for _, v in plot:GetDescendants() do
		if v:HasTag("ArtifactSpot") then table.insert(artifactSpots, v) end
	end

	for _, v in artifactSpots do
		local isOccupied = scope:Value(false)
		scope:Hydrate(v) {
			[Fusion.AttributeOut("Occupied")] = isOccupied,
		}
		local placementArea = v:WaitForChild("PlacementArea")
		scope:Hydrate(placementArea) {
			[Fusion.Children] = scope:Computed(function(use, scope)
				if not use(isOccupied) then return end
				return scope:New("ProximityPrompt") {
					ActionText = "Pickup",
					RequiresLineOfSight = false,
					[Fusion.OnEvent("Triggered")] = function()
						print("pickup..?")
						local PickupArtifactRE =
							Net:RemoteEvent("PickupArtifact")
						PickupArtifactRE:FireServer(v)
					end,
				}
			end),
		}
	end
end

PlotSetSignal:Connect(trackPlot)
if PlotInfo.plot then trackPlot(PlotInfo.plot) end
