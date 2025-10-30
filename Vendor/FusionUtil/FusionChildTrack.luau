local ReplicatedStorage = game:GetService("ReplicatedStorage")

local oncePerFrame = require(ReplicatedStorage.Vendor.Util.oncePerFrame)

return function(scope, inst)
	local val = scope:Value(inst:GetChildren())
	local update = oncePerFrame(function()
		val:set(inst:GetChildren())
	end)
	table.insert(scope, inst.ChildAdded:Connect(update))
	table.insert(scope, inst.ChildRemoved:Connect(update))
	return val
end
