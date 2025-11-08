local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)

CollectionTrack("WheelInteract", function(a0: Instance)
	local prox = Instance.new("ProximityPrompt")
	prox.ActionText = "SPIN!"
	prox.Triggered:Connect(function()
		ActivePageValue:set("SpinWheel")
	end)
	prox.Parent = a0
end)
