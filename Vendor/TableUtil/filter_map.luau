return function<T, U>(t: { [T]: U }, filter_mapper: (U, T) -> any)
	local newTable = {}
	for key, value in t do
		local mapped = filter_mapper(value, key)
		if mapped then table.insert(newTable, mapped) end
	end

	return newTable
end
