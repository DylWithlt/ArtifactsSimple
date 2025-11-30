local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Legendary",
	CodexReward = {
		{
			Amount = 1600,
			Type = "Gold",
		},
	},
	BaseValue = 2600,
	ImageID = "rbxassetid://76224967714677",
	Name = "Large Ornate Hourglass",
	Description = "Highly decorated, flashy and complexly adorned with ornaments.",
	Chance = 0.0025,
	Toughness = 7,
	Digsite = "Magic",
	Endurance = 880,

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
