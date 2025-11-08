local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)

return function(model: Model, artifactinfo: { read Condition: unknown })
	local conditionData = Artifacts.Conditions[artifactinfo.Condition]
	if not (conditionData and conditionData.Effects) then return end

	local mainModel = model:FindFirstChild("PhysicalAsset")
	for _, part in (mainModel or model):GetDescendants() do
		if not (part:IsA("MeshPart") or part:IsA("BasePart")) then return end

		if
			part.Name == "Root"
			or part.Name == "BuildBounds"
			or part.Name == "VisitorObservation"
			or part.Name == "Handle"
		then
			continue
		end

		-- part.Color = Artifacts:GetColorFromCondition(artifactinfo.Condition)

		if not conditionData.Effects.TextureId then continue end
		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local overlay = Instance.new("Texture")
			overlay.Texture = conditionData.Effects.TextureId
			overlay.Transparency = conditionData.Effects.TextureTransparency
				or 0
			overlay.StudsPerTileU = conditionData.Effects.StudsPerTileU or 1
			overlay.StudsPerTileV = conditionData.Effects.StudsPerTileV or 1
			overlay.Face = face
			overlay.Parent = part
		end
	end
end
