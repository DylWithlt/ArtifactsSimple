local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
return function(player, inventoryEntry)
	local tool = Artifacts:GetTool(inventoryEntry.meta.Name)
	if not tool then return end

	tool = tool:Clone()
	tool:AddTag("ArtifactTool")
	tool:SetAttribute("ID", inventoryEntry.ID)
	tool:SetAttribute("Name", inventoryEntry.meta.Name)
	tool.Parent = player.Backpack
	return tool
end
