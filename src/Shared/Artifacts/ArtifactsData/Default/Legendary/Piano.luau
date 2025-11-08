local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Legendary",
	CodexReward = {
		{
			Amount = 3,
			Type = "Crate",
			Name = "Decoration Crate",
			Tier = 2,
		},
	},
	BaseValue = 2500,
	ImageID = "rbxassetid://82411780606634",
	Name = "Piano",
	Description = "An old piano, said to once house a palace.",
	Pedestal = "Floor Pedestal",
	Chance = 0.003,
	Toughness = 8,
	Digsite = "Spawn",
	Endurance = 760,

	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
