local ReplicatedStorage = game:GetService("ReplicatedStorage")
return {
	Rarity = "Epic",
	CodexReward = {
		{
			Type = "Display",
			Name = "Marble Pedestal",
			Amount = 2,
		},
	},
	BaseValue = 825,
	ImageID = "rbxassetid://87347979581906",
	Name = "Ancient Chess Board",
	Description = "Said to be a King's Chess Board.",
	Chance = 0.017,
	Toughness = 5.5,
	Digsite = "Spawn",
	Endurance = 480,

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
