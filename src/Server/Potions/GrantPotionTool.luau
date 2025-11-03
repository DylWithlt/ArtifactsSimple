local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Potions = require(ReplicatedStorage.Shared.Potions)
return function(
	player: Player,
	entry: {
		ID: string,
		meta: { potionName: string, durationInSeconds: number },
	}
)
	local tool = Potions:GetTool(entry.meta.potionName):Clone()
	tool:SetAttribute("ID", entry.ID)
	tool:SetAttribute("Name", entry.meta.potionName)
	tool:SetAttribute("Type", "Consumable")
	tool:AddTag("PotionTool")

	tool.Parent = player.Backpack
end
