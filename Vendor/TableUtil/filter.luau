return function<T, U>(t: { T }, predicate: (value: T, key: U) -> ())
	local newTable = {}

	for key, value in t do
		if predicate(value, key) then table.insert(newTable, value) end
	end

	return newTable
end
