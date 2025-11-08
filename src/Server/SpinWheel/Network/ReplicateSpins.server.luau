local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CheckDailySpin =
	require(ServerScriptService.Server.SpinWheel.CheckDailySpin)
local Net = require(ReplicatedStorage.Packages.Net)
local SpinsUpdated =
	require(ServerScriptService.Server.SpinWheel.Signals.SpinsUpdated)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)

local UpdateSpinWheelRE = Net:RemoteEvent("UpdateSpinWheelRE")

local function upd(player)
	local wheelSpin = WheelSpinComponent.get(player)
	if not wheelSpin then return end

	CheckDailySpin(player)

	UpdateSpinWheelRE:FireClient(player, wheelSpin)
end

WheelSpinComponent.onAdded:Connect(upd)
SpinsUpdated:Connect(upd)
