local Passes = {}

Passes.Data = {
	{
		Name = "50PercentIncomeBoost",
		passId = 123,
	},
	{
		Name = "MoreLuck",
		passId = 123,
	},
	{
		Name = "AutoSell",
		passId = 123,
	},
	{
		Name = "VIP",
		passId = 123,
	},
}

Passes.FromPassId = {}
Passes.FromName = {}

for _, v in Passes.Data do
	Passes.FromPassId[v.passId] = v
	Passes.FromName[v.Name] = v
end

return Passes
