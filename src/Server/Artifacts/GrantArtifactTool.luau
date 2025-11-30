local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AddConditionTexture =
	require(ReplicatedStorage.Shared.Artifacts.AddConditionTexture)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local EnableArtifactModifier =
	require(ReplicatedStorage.Shared.Artifacts.EnableArtifactModifier)
return function(player, inventoryEntry)
	local tool = Artifacts:GetTool(inventoryEntry.meta.Name)
	if not tool then return end

	local aritfactData = Artifacts.Data[inventoryEntry.meta.Name]
	if not aritfactData then return end

	-- print("granting artifact tool", debug.traceback())

	tool = tool:Clone()
	tool:AddTag("ArtifactTool")
	tool:SetAttribute("ID", inventoryEntry.ID)
	tool:SetAttribute("Favorited", inventoryEntry.Favorited)
	tool:SetAttribute("Name", inventoryEntry.meta.Name)
	tool:SetAttribute("Rarity", aritfactData.Rarity)
	tool:SetAttribute("Condition", inventoryEntry.meta.Condition)
	tool:SetAttribute("ConditionValue", inventoryEntry.meta.Multiplier)
	tool:SetAttribute(
		"Value",
		Artifacts:GetValueFromArtifact(inventoryEntry.meta)
	)
	tool:SetAttribute("Size", inventoryEntry.meta.Size)
	tool:SetAttribute("Type", "Artifact")
	tool:SetAttribute("Modifier", inventoryEntry.meta.Modifier)

	EnableArtifactModifier(tool, inventoryEntry.meta)
	AddConditionTexture(tool, inventoryEntry.meta)

	tool.Parent = player.Backpack
	return tool
end
