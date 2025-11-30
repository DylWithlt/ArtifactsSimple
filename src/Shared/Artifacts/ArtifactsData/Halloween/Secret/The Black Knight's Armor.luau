local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "The Black Knight's Armor",
	Rarity = "Secret",
	Toughness = 17.5,
	Endurance = 3400,
	BaseValue = 220000,
	Chance = 0.00004,
	ImageID = "rbxassetid://125142756481022",
	Digsite = "Halloween25",
	Description = "An ancient Black Knight's Armor, it's too heavy to put on.",

	CodexReward = {
		{ Type = "Candy", Amount = 700 },
	},

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
