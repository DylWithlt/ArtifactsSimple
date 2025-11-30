local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Secret",
	CodexReward = {
		{
			Amount = 8000,
			Type = "Gold",
		},
	},
	BaseValue = 75000,
	ImageID = "rbxassetid://105789186791254",
	Name = "Wise Magic 8-Ball",
	Description = "Am I ever going to find you? As I see it, yes.",
	Chance = 0.00015,
	Toughness = 15,
	Digsite = "Tools",
	Endurance = 2000,

	Pedestal = "Grand Display Case",
	equipAnim = ReplicatedStorage.Assets.Animations.WiseBallIdle,
}
