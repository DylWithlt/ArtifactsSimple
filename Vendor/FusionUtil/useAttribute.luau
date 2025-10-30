local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function useAttribute(scope, inst: Instance, attr: string)
	local v = scope:Value(inst:GetAttribute(attr))
	local upd = function()
		v:set(inst:GetAttribute(attr))
	end
	table.insert(scope, inst:GetAttributeChangedSignal(attr):Connect(upd))
	return v
end

return useAttribute
