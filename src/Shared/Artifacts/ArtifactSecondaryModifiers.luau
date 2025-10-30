return {
	-- Anywhere
	Shiny = {
		Name = "Shiny",
		Multiplier = 2,
		Order = 5,
		Color = Color3.fromRGB(255, 255, 100),
		Effects = {
			Variant = "Shiny",
		},
		Chance = 1,
	},

	-- Weather Events
	Wet = {
		Name = "Wet",
		Multiplier = 1.2,
		Order = 1,
		Color = Color3.fromRGB(172, 229, 255),
		Effects = {
			Variant = "Wet",
		},
		Chance = 15,
	},
	Shocked = {
		Name = "Shocked",
		Multiplier = 1.5,
		Order = 3,
		Color = Color3.fromRGB(0, 136, 255),
		Effects = {
			Variant = "Shocked",
		},
		Chance = 5,
	},
	Frozen = {
		Name = "Frozen",
		Multiplier = 1.4,
		Order = 2,
		Color = Color3.fromRGB(0, 136, 255),
		Effects = {
			Variant = "Frozen",
		},
		Chance = 5,
	},
	Moonlit = {
		Name = "Moonlit",
		Multiplier = 1.2,
		Order = 4,
		Color = Color3.fromRGB(183, 236, 255),
		Effects = {
			Variant = "Moonlit",
		},
		Chance = 1,
	},

	Starstruck = {
		Name = "Starstruck",
		Multiplier = 1.5,
		Order = 6,
		Color = Color3.fromRGB(132, 28, 172),
		Effects = {
			Variant = "Starstruck",
		},
		Chance = 5,
	},
	-- Admin Exclusive Events
	--Bloody = {
	--	Name = "Bloody",
	--	Multiplier = 500,
	--	Order = 12,
	--	Color = Color3.fromRGB(255, 0, 4),
	--	Effects = {
	--		Variant = "Bloody"
	--	},
	--	Chance = 100,
	--},
	-- Shovel Exclusive

	Obsidian = {
		Name = "Obsidian",
		Multiplier = 1.5,
		Order = 4,
		Color = Color3.fromRGB(146, 0, 236),
		Chance = 5,
		ConditionType = "ShovelEquipped",
		ShovelName = "ObsidianShovel",
	},
}
