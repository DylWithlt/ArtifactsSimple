local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Products = require(ReplicatedStorage.Shared.Products.Products)
local PlaytimeRewardsData = {}
PlaytimeRewardsData.Data = {
	{
		TimeReqInSeconds = 0,
	},
	{
		TimeReqInSeconds = 30,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 60 + 30,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 2 * 60 + 30,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 5 * 60,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 10 * 60,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 15 * 60,
		Product = Products.fromName.Skip1,
	},
	{
		TimeReqInSeconds = 20 * 60,
		Product = Products.fromName.Skip2,
	},
	{
		TimeReqInSeconds = 30 * 60,
		Product = Products.fromName.Skip2,
	},
	{
		TimeReqInSeconds = 60 * 60,
		Product = Products.fromName.Skip3,
	},
	{
		TimeReqInSeconds = 90 * 60,
		Product = Products.fromName.Skip4,
	},
	{
		TimeReqInSeconds = 120 * 60,
		Product = Products.fromName.Skip5,
	},
}

PlaytimeRewardsData.fromKey = {}
for _, v in PlaytimeRewardsData.Data do
	PlaytimeRewardsData.fromKey[`{v.TimeReqInSeconds}`] = v
end

return PlaytimeRewardsData
