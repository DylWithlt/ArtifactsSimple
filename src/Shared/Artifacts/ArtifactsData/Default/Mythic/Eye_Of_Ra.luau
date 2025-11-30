local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Mythic",
	CodexReward = {
		{
			Amount = 3200,
			Type = "Gold",
		},
	},
	BaseValue = 11000,
	ImageID = "rbxassetid://138721086066260",
	Name = "Eye Of Ra",
	Description = "A powerful slab of egyptian history, representing the Sun God.",
	Chance = 0.0004,
	Toughness = 14,
	Digsite = "Spawn",
	Endurance = 2048,

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
