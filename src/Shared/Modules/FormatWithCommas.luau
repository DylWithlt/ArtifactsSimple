local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

return function(number)
	local s = tostring(number)
	local neg = s:sub(1, 1) == "-" and "-" or ""
	s = s:gsub("-", "")
	s = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	s = s:gsub("^,", "")
	return neg .. s
end
