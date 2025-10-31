return {
	Name = "GiveGold",
	Aliases = { "gold" },
	Description = "Adds gold to players.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to add playtime to.",
		},
		{
			Type = "number",
			Name = "amount",
			Description = "amount of time to add.",
		},
	},
}
