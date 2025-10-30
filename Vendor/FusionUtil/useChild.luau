local ReplicatedStorage = game:GetService("ReplicatedStorage")

local oncePerFrame = require(ReplicatedStorage.Vendor.Util.oncePerFrame)

local function useChild(scope, inst: Instance, target: string)
	if not target or not inst then
		warn("no target or no instance for useChild", debug.traceback())
		return scope:Value()
	end

	local v = scope:Value(inst:FindFirstChild(target))
	local upd = oncePerFrame(function()
		v:set(inst:FindFirstChild(target))
	end)
	table.insert(scope, inst.ChildAdded:Connect(upd))
	table.insert(scope, inst.ChildRemoved:Connect(upd))

	return v
end

return useChild
