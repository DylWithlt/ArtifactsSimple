local ServerScriptService = game:GetService("ServerScriptService")

local SpinsUpdated =
	require(ServerScriptService.Server.SpinWheel.Signals.SpinsUpdated)
local WheelSpinComponent =
	require(ServerScriptService.Server.Player.Components.WheelSpinComponent)
return function(player: Player, amount: number?)
	local wheelInfo = WheelSpinComponent.get(player)
	if not wheelInfo then return end

	wheelInfo.spins += amount or 1

	SpinsUpdated:Fire(player)
end
