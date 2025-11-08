local ServerScriptService = game:GetService("ServerScriptService")

local CheckDailySpin =
	require(ServerScriptService.Server.SpinWheel.CheckDailySpin)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)

local function upd(player)
	CheckDailySpin(player)
end

WheelSpinComponent.onAdded:Connect(upd)
