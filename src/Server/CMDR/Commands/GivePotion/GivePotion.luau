return {
	Name = "GivePotion",
	Aliases = { "potion" },
	Description = "Adds potion to players inventories.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to give potions to.",
		},
		{
			Type = "potion",
			Name = "potionName",
			Description = "The name of a potion",
		},
		{
			Type = "duration",
			Name = "duration",
			Description = "Potion effect length.",
		},
	},
}
