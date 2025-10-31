return {
	Name = "GiveAllArtifact",
	Aliases = { "giveall" },
	Description = "Adds all artifact to players inventories.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to add playtime to.",
		},
	},
}
