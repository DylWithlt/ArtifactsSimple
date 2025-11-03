local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
return function(scope, uiLayout: UIListLayout | UIGridLayout, offset: number?)
	local a = scope:Value(uiLayout.AbsoluteContentSize)
	scope:Hydrate(uiLayout) {
		[Fusion.Out("AbsoluteContentSize")] = a,
	}
	return scope:Computed(function(use)
		return UDim2.fromOffset(0, use(a).Y + (offset or 0))
	end)
end
