local ServerScriptService = game:GetService("ServerScriptService")

local GrantSpin = require(ServerScriptService.Server.SpinWheel.GrantSpin)
local SpinsUpdated =
	require(ServerScriptService.Server.SpinWheel.Signals.SpinsUpdated)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)
return function(player)
	local wheelSpin = WheelSpinComponent.get(player)
	local today = DateTime.now().UnixTimestamp // (24 * 60 * 60)

	if today == wheelSpin.day then return end

	wheelSpin.day = today

	warn("giving extra spin")
	GrantSpin(player)
end
