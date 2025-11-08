return {
	Name = "GiveGamepass",
	Aliases = { "givepass" },
	Description = "Adds gamepasses to players free.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to add gamepass to.",
		},
		{
			Type = "gamepass",
			Name = "gamepass",
			Description = "The name of the gamepass to give.",
		},
	},
}
