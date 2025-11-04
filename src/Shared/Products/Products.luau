local Products = {}

Products.Data = {
	{
		Name = "StarterPack1",
		ProductId = 123,
	},
	{
		Name = "StarterPack2",
		ProductId = 123,
	},
	{
		Name = "StarterPack3",
		ProductId = 123,
	},
	{
		Name = "Gold1",
		ProductId = 123,
	},
	{
		Name = "Gold2",
		ProductId = 123,
	},
	{
		Name = "Gold3",
		ProductId = 123,
	},
	{
		Name = "Gold4",
		ProductId = 123,
	},
	{
		Name = "Gold5",
		ProductId = 123,
	},
	{
		Name = "ServerLuck1",
		ProductId = 123,
	},
	{
		Name = "ServerLuck2",
		ProductId = 123,
	},
	{
		Name = "ServerLuck3",
		ProductId = 123,
	},
	{
		Name = "LuckPotion",
		ProductId = 123,
	},
	{
		Name = "IncomePotion",
		ProductId = 123,
	},
	{
		Name = "FullAutoPotion",
		ProductId = 123,
	},
}

Products.fromName = {}

for _, v in Products.Data do
	Products.formName[v.Name] = v
end

return Products
