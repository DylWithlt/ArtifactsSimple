local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
return function(player, inventoryEntry)
	local tool = Artifacts:GetTool(inventoryEntry.meta.Name)
	if not tool then return end

	local aritfactData = Artifacts.Data[inventoryEntry.meta.Name]
	if not aritfactData then return end

	tool = tool:Clone()
	tool:AddTag("ArtifactTool")
	tool:SetAttribute("ID", inventoryEntry.ID)
	tool:SetAttribute("Favorited", inventoryEntry.Favorited)
	tool:SetAttribute("Name", inventoryEntry.meta.Name)
	tool:SetAttribute("Rarity", aritfactData.Rarity)
	tool:SetAttribute("ConditionValue", inventoryEntry.meta.Multiplier)
	tool:SetAttribute(
		"Value",
		Artifacts:GetValueFromArtifact(
			inventoryEntry.meta.Name,
			inventoryEntry.meta.Modifier,
			inventoryEntry.meta.Secondary,
			inventoryEntry.meta.Condition,
			inventoryEntry.meta.Variant,
			inventoryEntry.meta.Multiplier
		)
	)
	tool:SetAttribute("Type", "Artifact")
	tool.Parent = player.Backpack
	return tool
end
