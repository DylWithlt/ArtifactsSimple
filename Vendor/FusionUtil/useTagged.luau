local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local oncePerFrame = require(ReplicatedStorage.Vendor.Util.oncePerFrame)

return function(scope, tag)
	local val = scope:Value(CollectionService:GetTagged(tag))
	local update = oncePerFrame(function()
		val:set(CollectionService:GetTagged(tag))
	end)

	table.insert(scope, CollectionService:GetInstanceAddedSignal(tag):Connect(update))
	table.insert(scope, CollectionService:GetInstanceRemovedSignal(tag):Connect(update))
	return val
end
