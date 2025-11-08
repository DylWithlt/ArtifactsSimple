local RebirthData = {}

RebirthData.Data = { -- order matters here
	{
		Tier = 1,
		GoldRequirement = 30e6,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "IncomeBoost",
				Amount = 0.05,
			},
		},
	},
	{
		Tier = 2,
		GoldRequirement = 150e6,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "IncomeBoost",
				Amount = 0.1,
			},
		},
	},
	{
		Tier = 3,
		GoldRequirement = 750e6,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "Luck",
				Amount = 0.05,
			},
		},
	},
	{
		Tier = 4,
		GoldRequirement = 3.75e9,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "IncomeBoost",
				Amount = 0.15,
			},
		},
	},
	{
		Tier = 5,
		GoldRequirement = 18.75e9,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "IncomeBoost",
				Amount = 0.15,
			},
		},
	},
	{
		Tier = 6,
		GoldRequirement = 750e6,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "Luck",
				Amount = 0.05,
			},
		},
	},
	{
		Tier = 7,
		GoldRequirement = 18.75e9,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "Luck",
				Amount = 0.05,
			},
		},
	},
	{
		Tier = 8,
		GoldRequirement = 90e9,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "Luck",
				Amount = 0.05,
			},
		},
	},
	{
		Tier = 9,
		GoldRequirement = 450e9,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "IncomeBoost",
				Amount = 0.15,
			},
		},
	},
	{
		Tier = 10,
		GoldRequirement = 2.25e12,
		Rewards = {
			{
				Type = "Slots",
				Amount = 1,
			},
			{
				Type = "Luck",
				Amount = 0.05,
			},
		},
	},
}

return RebirthData
