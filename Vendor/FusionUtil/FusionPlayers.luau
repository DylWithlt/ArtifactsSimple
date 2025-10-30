local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local oncePerFrame = require(ReplicatedStorage.Vendor.Util.oncePerFrame)

local scope = Fusion.scoped(Fusion)

local val = nil
return function()
	if val then
		return val
	end
	val = scope:Value(Players:GetPlayers())
	local update = oncePerFrame(function()
		val:set(Players:GetPlayers())
	end)
	table.insert(scope, Players.PlayerAdded:Connect(update))
	table.insert(scope, Players.PlayerRemoving:Connect(update))
	return val
end
