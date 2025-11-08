local ServerScriptService = game:GetService("ServerScriptService")

local RebirthChanged =
	require(ServerScriptService.Server.Rebirth.Signals.RebirthChanged)
local RebirthComponent =
	require(ServerScriptService.Server.Player.Components.RebirthComponent)

local function upd(player)
	local rebirthComp = RebirthComponent.get(player)
	player:SetAttribute(
		"Rebirths",
		rebirthComp and rebirthComp.rebirthLevel or 0
	)
end

RebirthChanged:Connect(upd)
RebirthComponent.onAdded:Connect(upd)
