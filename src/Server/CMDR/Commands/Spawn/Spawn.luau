return {
	Name = "Spawn",
	Aliases = {},
	Description = "Adds decorations to players inventories.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to add playtime to.",
		},
		{
			Type = "artifact",
			Name = "artifact",
			Description = "The name of the artifact to spawn.",
		},
	},
}
