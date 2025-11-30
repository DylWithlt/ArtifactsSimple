local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "Vampire's Throne",
	Rarity = "Mythic",
	Toughness = 14.5,
	Endurance = 2200,
	BaseValue = 21000,
	Chance = 0.0004,
	ImageID = "rbxassetid://140173616320530",
	Digsite = "Halloween25",
	Description = "Wonder what happens if I sit on this",

	CodexReward = {
		{ Type = "Candy", Amount = 250 },
	},

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
