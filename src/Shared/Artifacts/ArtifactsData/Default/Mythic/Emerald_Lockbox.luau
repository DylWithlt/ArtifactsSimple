local ReplicatedStorage = game:GetService("ReplicatedStorage")

return {
	Rarity = "Mythic",
	CodexReward = {
		{
			Amount = 5,
			Type = "Crate",
			Name = "Decoration Crate",
			Tier = 2,
		},
	},
	BaseValue = 6600,
	ImageID = "rbxassetid://84038552174799",
	Name = "Emerald Lockbox",
	Description = "An Emerald Lockbox, maybe I could open this?",
	Chance = 0.0008,
	Toughness = 11,
	Digsite = "Valuable",
	Endurance = 1500,

	Pedestal = "Premium Pedestal",
	equipAnim = ReplicatedStorage.Assets.Animations.BigArtifact,
}
