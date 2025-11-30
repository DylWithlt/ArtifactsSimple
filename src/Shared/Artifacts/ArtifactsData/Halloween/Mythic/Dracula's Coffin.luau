local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Name = "Dracula's Coffin",
	Rarity = "Mythic",
	Toughness = 12.85,
	Endurance = 1860,
	BaseValue = 13500,
	Chance = 0.0007,
	ImageID = "rbxassetid://89794483093583",
	Digsite = "Halloween25",
	Description = "Dracula must've slept cozy in here",

	CodexReward = {
		{ Type = "Candy", Amount = 250 },
	},

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
