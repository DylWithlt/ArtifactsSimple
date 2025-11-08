local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(scope, val)
	return scope:Computed(function(use)
		return not use(val)
	end)
end
