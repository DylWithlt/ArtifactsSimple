local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Main = require(ReplicatedStorage.Vendor.FormatNumber.Main)

local abbreviations = Main.Notation.compactWithSuffixThousands {
	"K",
	"M",
	"B",
	"T",
	"Qa",
	"Qn",
	"Sx",
	"Sp",
	"Oc",
	"No",
	"De",
}

local NumberFormatter = Main.NumberFormatter
	.with()
	:Notation(abbreviations)
	:Precision(Main.Precision.integer():WithMinDigits(3))

return function(number: number)
	local res = NumberFormatter:Format(number)
	-- print("formatting", number, res)
	return res
end
