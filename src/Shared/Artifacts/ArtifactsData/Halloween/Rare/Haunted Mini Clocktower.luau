local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "Haunted Mini Clocktower",
	Rarity = "Rare",
	Toughness = 5.4,
	Endurance = 440,
	BaseValue = 600,
	Chance = 0.025,
	ImageID = "rbxassetid://109859237916142",
	Digsite = "Halloween25",
	Description = "Modeled after a famous structure",

	CodexReward = {
		{ Type = "Candy", Amount = 20 },
	},

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
