local RunService = game:GetService("RunService")
local GroupPermissionRole = 49

return function(player)
	return not player
		or player:GetRankInGroup(game.CreatorId) >= GroupPermissionRole
		or RunService:IsStudio()
end
