local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "Organ Piano",
	Rarity = "Secret",
	Toughness = 21.5,
	Endurance = 4000,
	BaseValue = 280000,
	Chance = 0.00003,
	ImageID = "rbxassetid://100845956736059",
	Digsite = "Halloween25",
	Description = "An ancient Black Knight's Armor, it's too heavy to put on.",

	CodexReward = {
		{ Type = "Candy", Amount = 700 },
	},

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
