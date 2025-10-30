return {
	Common = {
		Name = "Common",
		Color = Color3.fromRGB(155, 155, 155),
		Gradient = ColorSequence.new(
			Color3.fromRGB(155, 155, 155),
			Color3.fromRGB(155, 155, 155)
		),
		EarningsMultiplier = 0.28, -- 28% earnings
		Weight = 5427.030447,
		Penality = 0.07,
		Decay = 1,
	},
	Uncommon = {
		Name = "Uncommon",
		Color = Color3.fromRGB(30, 255, 0),
		Gradient = ColorSequence.new(
			Color3.new(0.780392, 1, 0.717647),
			Color3.new(0.321569, 0.54902, 0.235294)
		),
		Weight = 2471.237079,
		EarningsMultiplier = 0.17, -- 17% earnings
		Penality = 0.06,
		Decay = 1,
	},
	Rare = {
		Name = "Rare",
		Color = Color3.fromRGB(0, 112, 255),
		Gradient = ColorSequence.new(
			Color3.new(0.164706, 0.52549, 1),
			Color3.new(0.0862745, 0.309804, 0.666667)
		),
		Weight = 1017.568209,
		EarningsMultiplier = 0.12, -- 12% earnings
		Penality = 0.06,
		Decay = 1,
	},
	Epic = {
		Name = "Epic",
		Color = Color3.fromRGB(163, 53, 238),
		Gradient = ColorSequence.new(
			Color3.fromRGB(182, 16, 238),
			Color3.fromRGB(163, 53, 238)
		),
		Weight = 82.374569,
		EarningsMultiplier = 0.09, -- 9% earnings
		Penality = 0.05,
		Decay = 1,
	},
	Legendary = {
		Name = "Legendary",
		Color = Color3.fromRGB(255, 128, 0),
		Gradient = ColorSequence.new(
			Color3.new(1, 0.694118, 0.0823529),
			Color3.new(0.796078, 0.356863, 0)
		),
		Weight = 5.814675,
		EarningsMultiplier = 0.06, -- 6% earnings
		Penality = 0.04,
		Decay = 1,
	},
	Mythic = {
		Name = "Mythic",
		Color = Color3.fromRGB(255, 0, 110),
		Gradient = ColorSequence.new(
			Color3.fromRGB(255, 0, 110),
			Color3.fromRGB(97, 0, 42)
		),
		Weight = 1.453669,
		EarningsMultiplier = 0.03, -- 3% earnings
		Penality = 0.03,
		Decay = 0.5,
	},
	Secret = {
		Name = "Secret",
		Color = Color3.fromRGB(255, 255, 255),
		Gradient = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(1, 1, 1)),
		Weight = 0.271352,
		EarningsMultiplier = 0.005, -- 0.5% earnings
		Penality = 0.03,
		Decay = 0.2,
	},
}
