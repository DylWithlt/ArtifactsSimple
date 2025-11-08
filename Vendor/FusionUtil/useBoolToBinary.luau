local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(scope, val)
	return scope:Computed(function(use): boolean
		return if use(val) then 1 else 0
	end)
end
