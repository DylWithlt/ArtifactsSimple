local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EvaluateColorSequence =
	require(ReplicatedStorage.Shared.Modules.EvaluateColorSequence)

return function(text: string, colorSequence: ColorSequence)
	local richText = ""
	local length = #text

	for i = 1, length do
		local alpha = (length > 1) and ((i - 1) / (length - 1)) or 0
		local color = EvaluateColorSequence(colorSequence, alpha)
		local hex = string.format(
			"#%02X%02X%02X",
			math.floor(color.R * 255),
			math.floor(color.G * 255),
			math.floor(color.B * 255)
		)
		local char = text:sub(i, i)
		richText ..= string.format('<font color="%s">%s</font>', hex, char)
	end

	return richText
end
