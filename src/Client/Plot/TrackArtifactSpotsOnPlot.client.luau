local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)
local PlotSetSignal =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotSetSignal)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)

local scope = Fusion.scoped(Fusion)

local function hydrateSpot(v)
	local isOccupied = useAttribute(scope, v, "Occupied")
	local placementArea = v:WaitForChild("PlacementArea")
	scope:Hydrate(placementArea) {
		[Fusion.Children] = scope:Computed(function(use, scope)
			if not use(isOccupied) then return end
			return scope:New("ProximityPrompt") {
				ActionText = "Pickup",
				RequiresLineOfSight = false,
				MaxActivationDistance = 12,
				[Fusion.OnEvent("Triggered")] = function()
					local PickupArtifactRE = Net:RemoteEvent("PickupArtifact")
					PickupArtifactRE:FireServer(v)
				end,
			}
		end),
	}
end

local function trackPlot(plot)
	CollectionService:GetInstanceAddedSignal("ArtifactSpot")
		:Connect(function(inst)
			if inst:IsDescendantOf(plot) then hydrateSpot(inst) end
		end)
	for _, v in plot:GetDescendants() do
		if v:HasTag("ArtifactSpot") then hydrateSpot(v) end
	end
end

PlotSetSignal:Connect(trackPlot)
if PlotInfo.plot then trackPlot(PlotInfo.plot) end
