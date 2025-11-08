local StarterPlayer = game:GetService("StarterPlayer")

local HeaderNotification = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.HeaderNotification
)

local GlobalNotification = nil
return function(config)
	if not GlobalNotification then
		GlobalNotification = HeaderNotification.new()
	end

	-- print("config", config)
	GlobalNotification:AddToQueue(config)
end
