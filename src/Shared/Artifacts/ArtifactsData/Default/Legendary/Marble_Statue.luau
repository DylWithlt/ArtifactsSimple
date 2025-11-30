local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Legendary",
	CodexReward = {
		{
			Amount = 1600,
			Type = "Gold",
		},
	},
	BaseValue = 2200,
	ImageID = "rbxassetid://117378821392016",
	Name = "Marble Statue",
	Description = "A statue ornately created by a Lord.",
	Chance = 0.0035,
	Toughness = 8,
	Digsite = "Spawn",
	Endurance = 750,

	Pedestal = "Floor Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
