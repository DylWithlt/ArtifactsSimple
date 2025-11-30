local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "Iron Maiden",
	Rarity = "Mythic",
	Toughness = 10.5,
	Endurance = 1620,
	BaseValue = 12000,
	Chance = 0.0008,
	ImageID = "rbxassetid://95669531139934",
	Digsite = "Halloween25",
	Description = "Yikes, don't want to get stuck in that.",

	CodexReward = {
		{ Type = "Candy", Amount = 250 },
	},

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
