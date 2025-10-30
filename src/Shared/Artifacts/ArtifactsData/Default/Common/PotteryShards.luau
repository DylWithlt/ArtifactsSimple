return {
	Name = "Pottery Shards",
	Rarity = "Common",
	Toughness = 3,
	Endurance = 48,
	BaseValue = 20,
	Chance = 0.15,
	ImageID = "rbxassetid://78973877481473",
	Digsite = "Ancient",
	Description = "Ancient shards of potery used in peoples daily lives.",

	Variants = {
		Circle_Shard = {
			Chance = 0.2, -- 20% chance
			Multiplier = 1,
		},
		Lolipop_Shard = {
			Chance = 0.2, -- 20% chance
			Multiplier = 1,
		},
		Wave_Shard = {
			Chance = 0.01, -- 1% chance
			Multiplier = 2,
		},
		Diamond_Shard = {
			Chance = 0.2, -- 20% chance
			Multiplier = 1,
		},
	},

	CodexReward = {
		{
			Type = "Potion",
			Name = "Power Potion",
			Duration = 15 * 60,
			Amount = 1,
		},
	},
}
