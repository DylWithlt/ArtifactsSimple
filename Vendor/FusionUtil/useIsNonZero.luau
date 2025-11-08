local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(scope, val, epsilon)
	return scope:Computed(function(use)
		return use(val) >= (epsilon or 0.1)
	end)
end
