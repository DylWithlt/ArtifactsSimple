local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Secret",
	CodexReward = {
		{
			Amount = 3,
			Type = "Crate",
			Name = "Premium Decoration Crate",
			Tier = 1,
		},
	},
	BaseValue = 140000,
	ImageID = "rbxassetid://111758192019636",
	Name = "Excalibur",
	Description = "He who holds the sword shall be king.",
	Pedestal = "Rock Pedestal",
	Chance = 0.0001,
	Toughness = 20,
	Digsite = "Spawn",
	Endurance = 2300,

	equipAnim = ReplicatedStorage.Assets.Animations.ExcaliburIdle,
}
