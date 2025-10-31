return {
	Name = "GiveArtifact",
	Aliases = { "artifact" },
	Description = "Adds artifact to players inventories.",
	Group = "Admin",
	Args = {
		{
			Type = "players",
			Name = "players",
			Description = "Players to add playtime to.",
		},
		{
			Type = "artifact",
			Name = "artifact_name",
			Description = "The name of an artifact",
		},
		{
			Type = "number",
			Name = "amount",
			Description = "amount of time to add.",
		},
	},
}
