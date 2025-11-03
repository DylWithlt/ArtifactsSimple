local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)

local player = Players.LocalPlayer

local function instAdded(inst)
	inst.Touched:Connect(function(part)
		local character = player.Character
		if not character then return end
		if not part:IsDescendantOf(character) then return end
		local plot = PlotInfo.plot
		if not plot then return end
		local _spawn = plot:FindFirstChild("Spawn")
		if not _spawn then return end

		character:PivotTo(_spawn:GetPivot())
	end)
end

CollectionTrack("OutOfBounds", instAdded)
