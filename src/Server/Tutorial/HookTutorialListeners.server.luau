local ServerScriptService = game:GetService("ServerScriptService")

local StepHandlers = require(ServerScriptService.Server.Tutorial.StepHandlers)
local TutorialComponent =
	require(ServerScriptService.Server.Player.Components.TutorialComponent)
local TutorialUpdated =
	require(ServerScriptService.Server.Tutorial.TutorialUpdated)

local function upd(player)
	local tutorial = TutorialComponent.get(player)
	if not tutorial then return end

	tutorial.jan:Cleanup()

	local handler = StepHandlers.lut[`{tutorial.data.step}`]
	if handler then tutorial.jan:Add(handler.track(player)) end
end

TutorialUpdated:Connect(upd)
TutorialComponent.onAdded:Connect(upd)
