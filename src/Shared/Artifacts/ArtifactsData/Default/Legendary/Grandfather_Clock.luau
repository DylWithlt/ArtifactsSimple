local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Legendary",
	CodexReward = {
		{
			Amount = 1600,
			Type = "Gold",
		},
	},
	BaseValue = 2900,
	ImageID = "rbxassetid://84707358022430",
	Name = "Grandfather Clock",
	Description = "A grandfather clock, a symbol of craftsmanship and heritage.",
	Chance = 0.0015,
	Toughness = 8,
	Digsite = "Tools",
	Endurance = 990,

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
