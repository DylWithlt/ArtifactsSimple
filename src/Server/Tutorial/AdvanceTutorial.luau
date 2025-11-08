local ServerScriptService = game:GetService("ServerScriptService")

local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local TutorialComponent =
	require(ServerScriptService.Server.Player.Components.TutorialComponent)
local TutorialUpdated =
	require(ServerScriptService.Server.Tutorial.TutorialUpdated)

return function(player)
	local tutorial = TutorialComponent.get(player)
	if not tutorial then return end
	if tutorial.data.finished then return end

	tutorial.data.step += 1
	if tutorial.data.step > 6 then
		-- NotifyPlayer:Fire(player, {
		-- 	Message = `Tutorial Completed!`,
		-- })
		tutorial.data.finished = true
	end

	TutorialUpdated:Fire(player)
end
