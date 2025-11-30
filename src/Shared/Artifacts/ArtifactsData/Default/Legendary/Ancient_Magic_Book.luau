local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Legendary",
	CodexReward = {
		{
			Amount = 1600,
			Type = "Gold",
		},
	},
	BaseValue = 3100,
	ImageID = "rbxassetid://79843746213674",
	Name = "Ancient Magic Book",
	Description = "An Ancient Magic Book.. not sure what this was used for.",
	Chance = 0.001,
	Toughness = 4,
	Digsite = "Magic",
	Endurance = 1080,

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
