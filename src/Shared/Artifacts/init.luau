local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Artifacts = {}

local ArtifactConditions =
	require(ReplicatedStorage.Shared.Artifacts.ArtifactConditions)
local ArtifactPrimaryModifiers =
	require(ReplicatedStorage.Shared.Artifacts.ArtifactPrimaryModifiers)
local ArtifactRarities =
	require(ReplicatedStorage.Shared.Artifacts.ArtifactRarities)
local ArtifactSecondaryModifiers =
	require(ReplicatedStorage.Shared.Artifacts.ArtifactSecondaryModifiers)
local ArtifactSizes = require(ReplicatedStorage.Shared.Artifacts.ArtifactSizes)
local getValues = require(ReplicatedStorage.Vendor.TableUtil.getValues)
local weldBetween = require(ReplicatedStorage.Vendor.weldBetween)

Artifacts.Rarities = ArtifactRarities
Artifacts.PrimaryModifiers = ArtifactPrimaryModifiers
Artifacts.SecondaryModifiers = ArtifactSecondaryModifiers
Artifacts.Conditions = ArtifactConditions
Artifacts.Sizes = ArtifactSizes

local rarityValues = getValues(Artifacts.Rarities)
table.sort(rarityValues, function(a, b)
	return a.Weight < b.Weight
end)
Artifacts.RarityOrderLUT = {}
for i, v in rarityValues do
	Artifacts.RarityOrderLUT[v.Name] = i
end

export type ArtifactType = {
	Name: string,
	Rarity: string,
	Chance: number,
	Description: string,
	Digsite: string,
}

Artifacts.Data = {} :: { [string]: ArtifactType }

function Artifacts:GetArtifact(name)
	return self.Data[name]
end

function Artifacts:GetRarity(rarityName)
	return self.Rarities[rarityName]
end

function Artifacts:GetInfoOf(name)
	return self.Data[name]
end

function Artifacts:GetPrimaryModifier(modifierName)
	return self.PrimaryModifiers[modifierName]
end

function Artifacts:GetSecondaryModifier(modifierName)
	return self.SecondaryModifiers[modifierName]
end

function Artifacts:GetCondition(conditionName)
	return self.Conditions[conditionName]
end

function Artifacts:GetRarityColorWithCondition(rarity, condition): Color3
	local rarityInfo = Artifacts.Rarities[rarity]
	local conditionInfo = Artifacts.Conditions[condition]
	if not rarityInfo then return Color3.fromRGB(255, 255, 255) end
	if not conditionInfo then return Color3.fromRGB(255, 255, 255) end
	local effects = conditionInfo.Effects
	if not effects then return Color3.fromRGB(255, 255, 255) end

	local brightness = effects.ColorBrightness or 1

	return rarityInfo.Color:Lerp(
		Color3.fromRGB(0, 0, 0),
		1 - math.clamp(brightness, 0, 1)
	)
end

function Artifacts:GetColorFromCondition(condition: string): Color3
	local conditionData = Artifacts.Conditions[condition]
	if not conditionData then return Color3.fromRGB(255, 255, 255) end
	local effects = conditionData.Effects
	if not effects then return Color3.fromRGB(255, 255, 255) end
	local brightness = effects.ColorBrightness or 1

	return Color3.new(
		math.clamp(brightness, 0, 1),
		math.clamp(brightness, 0, 1),
		math.clamp(brightness, 0, 1)
	)
end

function Artifacts:GetRandomArtifact()
	local artifactsByRarity = {}
	for artifactName, artifactData in pairs(self.Data) do
		local rarity = artifactData.Rarity
		if not artifactsByRarity[rarity] then artifactsByRarity[rarity] = {} end
		table.insert(artifactsByRarity[rarity], artifactName)
	end

	local totalWeight = 0
	for rarityName, rarityData in pairs(self.Rarities) do
		if artifactsByRarity[rarityName] then
			totalWeight += rarityData.Weight
		end
	end

	local randomValue = math.random() * totalWeight
	local currentWeight = 0
	local selectedRarity = nil

	for rarityName, rarityData in pairs(self.Rarities) do
		if artifactsByRarity[rarityName] then
			currentWeight += rarityData.Weight
			if randomValue <= currentWeight then
				selectedRarity = rarityName
				break
			end
		end
	end

	local artifactsInRarity = artifactsByRarity[selectedRarity]
	local randomIndex = math.random(1, #artifactsInRarity)
	local selectedArtifactName = artifactsInRarity[randomIndex]

	return selectedArtifactName, self.Data[selectedArtifactName]
end

function Artifacts:GetValueFromArtifact(artifactInfo: {})
	local artifactData = self.Data[artifactInfo.Name]
	if not artifactData then return 0 end

	local value = artifactData.BaseValue

	local conditionData = Artifacts.Conditions[artifactInfo.Condition]
	if conditionData then
		value *= conditionData.Multiplier or 1
	end

	value *= artifactInfo.Size or 1

	local baseValue = artifactData.BaseValue
	local totalValue = baseValue
	local primaryModifier = artifactInfo.primaryModifier
	if primaryModifier then
		local modifierData = Artifacts.PrimaryModifiers[primaryModifier]
		if modifierData then
			totalValue *= modifierData.Multiplier or 1
		end
	end

	if artifactInfo.secondaryModifiers then
		local secondaryTotal = 1
		for _, modifier in artifactInfo.secondaryModifiers do
			local modifierData = Artifacts.SecondaryModifiers
			if modifierData then
				if modifierData.Multiplier then
					secondaryTotal += (modifierData.Multiplier - 1) -- subtract 1 to make it additive
				end
			end
		end

		totalValue *= secondaryTotal
	end

	local variant = artifactInfo.variant
	if variant then
		local variantInfo = artifactData.Variants[variant]
		if variantInfo then
			totalValue *= variantInfo.Multiplier or 1
		end
	end

	return math.floor(value)
end

function Artifacts:GetConditionFromValue(conditionValue)
	for conditionName, conditionData in pairs(self.Conditions) do
		if
			conditionValue >= conditionData.MinValue
			and conditionValue <= conditionData.MaxValue
		then
			return conditionData
		end
	end
	return self.Conditions.Normal
end

function Artifacts:DominanteModifier(SecondaryModifiers: any)
	local highestModifier = nil
	local highestOrder = -1

	for _, modifier in pairs(SecondaryModifiers) do
		local modifierInfo = Artifacts.SecondaryModifiers[modifier]
		if not modifierInfo then continue end
		--warn(modifierInfo, highestOrder)

		if modifierInfo.Order and modifierInfo.Order > highestOrder then
			highestOrder = modifierInfo.Order
			highestModifier = modifierInfo
		end
	end

	return highestModifier
end

function Artifacts:ColorsPerModifierParts(
	modifierColorParts: any,
	SecondaryModifiers: any
)
	--local hueShift = 0.05
	--local satShift = 0.1
	--local valShift = 0.1

	local Dominant = Artifacts:DominanteModifier(SecondaryModifiers)

	if not Dominant then
		table.clear(modifierColorParts)
		return
	end

	local modifierColor = Dominant.Color

	--local h, s, v = modifierColor:ToHSV()

	for i, part in ipairs(modifierColorParts) do
		if not part:IsA("BasePart") and not part:IsA("MeshPart") then
			continue
		end

		--local newHue = (h + (i * hueShift)) % 1
		--local newSat = math.clamp(s + ((i % 2 == 0) and satShift or -satShift), 0, 1)
		--local newVal = math.clamp(v + (((i + 1) % 2 == 0) and valShift or -valShift), 0, 1)

		part.Color = modifierColor
	end

	table.clear(modifierColorParts)
end

function Artifacts:GetAllArtifacts()
	return self.Data
end

function Artifacts:GetTotalArtifactValues(PlacedArtifacts)
	local totalValue = 0
	if PlacedArtifacts and type(PlacedArtifacts) == "table" then
		for _, artifactInfo in pairs(PlacedArtifacts) do
			totalValue += Artifacts:GetValueFromArtifact(artifactInfo)
		end

		return totalValue
	end

	return 0
end

function Artifacts:GetModel(artifactName: string, variant: string?)
	local artifactModel =
		ReplicatedStorage.Assets.Artifacts:FindFirstChild(artifactName, true)

	-- local buildBounds = artifactModel:FindFirstChild("BuildBounds")
	-- if not buildBounds then
	-- 	buildBounds = artifactModel.PrimaryPart:Clone()
	-- 	buildBounds.Parent = artifactModel
	-- end

	return artifactModel
end

function Artifacts:GetVariant(artifactName, variant)
	local artifactModel =
		ReplicatedStorage.Assets.Artifacts:FindFirstChild(artifactName, true)
	if not artifactModel then return end
	artifactModel = artifactModel:Clone()

	if variant then
		for _, v in artifactModel:GetChildren() do
			if v:IsA("Model") and v.Name ~= variant then v:Destroy() end
		end
	end

	return artifactModel
end

local toolCache = {}
function Artifacts:GetTool(artifactName, variant)
	local cached = toolCache[artifactName]
	-- or ReplicatedStorage.Assets.Tools.Artifacts:FindFirstChild(
	-- 	artifactName,
	-- 	true
	-- )
	if cached then return cached end

	local tool = Instance.new("Tool")
	tool.Name = artifactName
	tool.CanBeDropped = false

	local model = Artifacts:GetModel(artifactName):Clone()
	if variant then
		for _, v in model:GetChildren() do
			if v:IsA("Model") and v.Name ~= variant then v:Destroy() end
		end
	end

	local handle = model:FindFirstChild("Handle")
		or model:FindFirstChild("Root")
	handle.Name = "Handle"
	handle.Parent = tool
	model.Parent = tool

	for _, v in tool:GetDescendants() do
		if not v:IsA("BasePart") then continue end
		v.Anchored = false
		v.CanCollide = false
		v.Massless = true

		if v == handle then continue end
		weldBetween(handle, v)
	end
	toolCache[artifactName] = tool

	return tool
end

function Artifacts:GetSizeName(sizeNumber): string?
	for _, v in Artifacts.Sizes do
		if v.sizeRange.Min <= sizeNumber and sizeNumber <= v.sizeRange.Max then
			return v.Name
		end
	end

	return nil
end

function Artifacts:GetOddsStr(artifactInfo)
	local artifactData = Artifacts.Data[artifactInfo.Name]

	local chance = artifactData.Chance

	local modifier = Artifacts.PrimaryModifiers[artifactInfo.Modifier]
	if modifier then
		chance *= modifier.Chance
	end

	local condition = Artifacts.Conditions[artifactInfo.Condition]
	if condition and condition.Chance then
		chance *= artifactInfo.Multiplier
	end

	local size = Artifacts.Sizes[Artifacts:GetSizeName(artifactInfo.Size)]
	if size and size.Weight then
		chance *= size.Weight
	end

	return `1/{math.ceil(1 / chance) * 232}`
end

function Artifacts:getSizeDisplay(sizeNumber)
	local sizeName = Artifacts:GetSizeName(sizeNumber)
	local sizeInfo = ArtifactSizes[sizeName]

	return `<font color="##{(sizeInfo and sizeInfo.Color or Color3.fromRGB(
		236,
		236,
		52
	)):ToHex()}">{sizeName}</font>`
end

function Artifacts:getModifierDisplay(modifierName)
	local modifierData = ArtifactPrimaryModifiers[modifierName]

	return `<font color="##{modifierData.Color:ToHex()}">{modifierData.Name}</font>`
end

function Artifacts:getConditionDisplay(conditionName)
	return `<font color="##{Artifacts:GetColorFromCondition(conditionName)
		:ToHex()}">{conditionName}</font>`
end

function Artifacts:getRichName(artifactName)
	local artifactInfo = Artifacts.Data[artifactName]
	local rarityData = Artifacts.Rarities[artifactInfo.Rarity]

	return `<font color="##{rarityData.Color:ToHex()}">{artifactInfo.Name}</font>`
end

function Artifacts:getArtifactString(artifactInfo)
	local pieces = {}
	if artifactInfo.Size then
		if Artifacts:GetSizeName(artifactInfo.Size) ~= "Normal" then
			table.insert(pieces, Artifacts:getSizeDisplay(artifactInfo.Size))
		end
	end
	if artifactInfo.Modifier then
		if artifactInfo.Modifier ~= "None" then
			table.insert(
				pieces,
				Artifacts:getModifierDisplay(artifactInfo.Modifier)
			)
		end
	end
	if artifactInfo.Condition then
		table.insert(
			pieces,
			Artifacts:getConditionDisplay(artifactInfo.Condition)
		)
	end
	if artifactInfo.Name then
		table.insert(pieces, Artifacts:getRichName(artifactInfo.Name))
	end

	return table.concat(pieces, " ")
end

-- Price Change
-- PriceHike.ScaleValues(Artifacts)

local function register(data)
	Artifacts.Data[data.Name] = data
end

local function validate(data)
	if typeof(data) ~= "table" then
		warn("data not table")
		return
	end

	if not data.Name then
		warn("data has no Name")
		return
	end
	if not data.Rarity then
		warn("data has no Rarity", data.Name)
		return
	end
	if not data.Chance then
		warn("data has no Chance", data.Name)
		return
	end
	if not data.Digsite then
		warn("data has no Digsite", data.Name)
		return
	end
	if not Artifacts:GetModel(data.Name) then
		warn("no matching model for artifact", data.Name)
		return
	end

	return true
end

for _, v in ReplicatedStorage.Shared.Artifacts.ArtifactsData:GetDescendants() do
	if not v:IsA("ModuleScript") then continue end

	local succ, moduleOrErr = pcall(function()
		return require(v)
	end)
	if not succ then
		warn("[ArtifactsInit]", v:GetFullName(), moduleOrErr)
		continue
	end
	if not validate(moduleOrErr) then continue end

	register(moduleOrErr)
end

return Artifacts
