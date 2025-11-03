local CollectionService = game:GetService("CollectionService")

return function(tag: string, func: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(func)
	for _, inst in CollectionService:GetTagged(tag) do
		func(inst)
	end
end
