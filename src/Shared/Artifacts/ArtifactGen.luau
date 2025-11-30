local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local deepCopy = require(ReplicatedStorage.Vendor.deepCopy)
local filter = require(ReplicatedStorage.Vendor.TableUtil.filter)
local getValues = require(ReplicatedStorage.Vendor.TableUtil.getValues)
local map = require(ReplicatedStorage.Vendor.TableUtil.map)
local reduce = require(ReplicatedStorage.Vendor.TableUtil.reduce)

local ArtifactGenerator = {}

export type ArtifactInfo = {
	Name: string,
	Modifier: string,
	Condition: string,
	Variant: string,
	ID: string,
	Secondary: { string },
	Multiplier: number,
	Endurance: number,
}

export type LuckModifier = {
	type: "additive" | "multiplicative" | "override",
	value: number,
	priority: number, -- Higher priority applies later
	filter: ((params: GenerationParams) -> boolean)?, -- Condition for applying this modifier
}

export type GenerationOverride = {
	-- Core generation overrides
	overrideArtifact: ((params: GenerationParams) -> string)?,
	overrideModifier: ((
		artifactName: string,
		params: GenerationParams
	) -> string)?,
	overrideConditionMultiplier: ((
		artifactName: string,
		params: GenerationParams
	) -> number)?,
	overrideCondition: ((
		multiplier: number,
		artifactName: string,
		params: GenerationParams
	) -> string)?,
	overrideVariant: ((artifactBase: any, params: GenerationParams) -> string)?,
	overrideSecondaryTraits: ((
		artifactName: string,
		params: GenerationParams
	) -> { string })?,
	overrideEndurance: ((
		artifactName: string,
		modifier: string,
		multiplier: number,
		params: GenerationParams
	) -> number)?,

	-- Post-generation hooks
	onArtifactGenerated: ((
		artifact: ArtifactInfo,
		params: GenerationParams
	) -> ArtifactInfo)?,

	-- Validation hooks (return false to reject and retry generation)
	validateArtifact: ((
		artifact: ArtifactInfo,
		params: GenerationParams
	) -> boolean)?,
}

export type GenerationParams = {
	-- Core generation parameters
	region: string?,
	forbiddenDigsites: { string }?,

	-- Enhanced luck system
	luckValue: number?, -- Base luck value
	luckModifiers: { LuckModifier }?, -- Array of luck modifiers to apply
	luckMultiplier: number?, -- Global luck multiplier

	-- Rarity controls
	allowedRarities: { string }?,
	forbiddenRarities: { string }?,
	forcedRarity: string?,
	rarityMultipliers: { [string]: number }?,
	rarityWeights: { [string]: number }?, -- Complete override of rarity weights

	-- Artifact controls
	forcedArtifact: string?,
	allowedArtifacts: { string }?,
	forbiddenArtifacts: { string }?,
	artifactWeights: { [string]: number }?, -- Complete override of artifact weights

	-- Modifier controls
	modifierMultiplier: number?,
	forcedModifier: string?,
	allowedModifiers: { string }?,
	forbiddenModifiers: { string }?,
	modifierWeights: { [string]: number }?, -- Complete override of modifier weights

	-- Condition controls
	minMultiplier: number?,
	maxMultiplier: number?,
	forcedCondition: string?,

	-- Variant controls
	forcedVariant: string?,

	-- Secondary trait controls
	secondaryChances: { [string]: number }?,
	forcedSecondary: { string }?,

	-- Override system
	overrides: GenerationOverride?,

	-- RNG control
	RNG: Random?,

	-- Generation limits
	maxGenerationAttempts: number?, -- How many times to retry if validation fails

	-- Metadata for override functions
	metadata: { [string]: any }?, -- Custom data that can be used by override functions
}

-- Default generation parameters
local DEFAULT_PARAMS: GenerationParams = {
	region = nil,
	luckValue = 0,
	luckModifiers = nil,
	luckMultiplier = 1,
	allowedRarities = nil,
	forbiddenRarities = nil,
	forcedRarity = nil,
	rarityMultipliers = nil,
	rarityWeights = nil,
	forcedArtifact = nil,
	allowedArtifacts = nil,
	forbiddenArtifacts = nil,
	artifactWeights = nil,
	modifierMultiplier = 1,
	forcedModifier = nil,
	allowedModifiers = nil,
	forbiddenModifiers = nil,
	modifierWeights = nil,
	minMultiplier = 0,
	maxMultiplier = 2.5,
	forcedCondition = nil,
	forcedVariant = nil,
	secondaryChances = { Shiny = 0.02 },
	forcedSecondary = nil,
	overrides = nil,
	RNG = nil,
	maxGenerationAttempts = 10,
	metadata = nil,
}

-- Custom weighted random function that supports RNG for seeded generation
function ArtifactGenerator._weightedRandom(
	values: { any },
	weights: { number },
	rng: Random?
): any
	if #values == 0 then return nil end

	if #values ~= #weights then
		error("Values and weights arrays must have the same length")
	end

	local total = 0
	for _, weight in ipairs(weights) do
		if weight < 0 then error("Weights cannot be negative") end
		total += weight
	end

	if total == 0 then
		-- If all weights are zero, choose uniformly at random
		local index = if rng
			then rng:NextInteger(1, #values)
			else math.random(1, #values)
		return values[index]
	end

	-- Generate random number using RNG if provided, otherwise use math.random
	local randomValue = if rng
		then rng:NextNumber() * total
		else math.random() * total

	local cursor = 0
	for i, weight in ipairs(weights) do
		cursor += weight
		if cursor >= randomValue then return values[i] end
	end

	-- Fallback (should rarely happen due to floating point precision)
	return values[1]
end

function ArtifactGenerator._buildRegionLootPool(params: GenerationParams)
	params = params or {}

	-- Start with a list (array) of all artifacts
	local allArtifactsList = getValues(Artifacts.Data) -- expects array of artifact tables

	-- Apply allowedArtifacts / forbiddenArtifacts filters (if provided)
	if params.allowedArtifacts then
		local allowedSet = {}
		for _, name in ipairs(params.allowedArtifacts) do
			allowedSet[name] = true
		end
		allArtifactsList = filter(allArtifactsList, function(a)
			return allowedSet[a.Name]
		end)
	end

	if params.forbiddenArtifacts then
		local forbiddenSet = {}
		for _, name in ipairs(params.forbiddenArtifacts) do
			forbiddenSet[name] = true
		end
		allArtifactsList = filter(allArtifactsList, function(a)
			return not forbiddenSet[a.Name]
		end)
	end

	local forbiddenSet = {}
	if params.forbiddenDigsites then
		for _, site in ipairs(params.forbiddenDigsites) do
			forbiddenSet[site] = true
		end
	end

	local pool = {}
	for _, a in ipairs(allArtifactsList) do
		local digsite = a.Digsite or "Global"
		local matchesRegion = not params.region
			or (digsite == "Global")
			or (params.region == digsite)

		local forbidden = forbiddenSet[digsite] or false

		if matchesRegion and not forbidden then table.insert(pool, a) end
	end

	-- Build rarity maps/lists from the pool
	local rarityToArtifacts = {}
	local raritySet = {}
	for _, a in ipairs(pool) do
		local r = a.Rarity or "Common"
		rarityToArtifacts[r] = rarityToArtifacts[r] or {}
		table.insert(rarityToArtifacts[r], a)
		raritySet[r] = true
	end

	local rarityList = {}
	for rName, _ in pairs(raritySet) do
		table.insert(rarityList, rName)
	end
	table.sort(rarityList) -- optional: stable order for debugging

	-- Compute chance sums per rarity (helpful if you want to weight rarities by their total artifact chance)
	local rarityChanceSums = {}
	for rName, list in pairs(rarityToArtifacts) do
		local sum = 0
		for _, art in ipairs(list) do
			sum = sum + (art.Chance or 0)
		end
		rarityChanceSums[rName] = sum
	end

	return {
		pool = pool,
		rarityList = rarityList,
		raritySet = raritySet,
		rarityToArtifacts = rarityToArtifacts,
		rarityChanceSums = rarityChanceSums,
		totalArtifacts = #pool,
	}
end

--[[
	Enhanced luck calculation system
]]
function ArtifactGenerator._calculateLuck(params: GenerationParams): number
	params = params or {}
	-- base luck (shovel / player base)
	local base = params.luckValue or 0

	-- default K for the diminishing-returns curve; can be overridden via params.luckK
	local K = params.luckK or 100

	-- No modifiers -> just apply curve to base and return
	if not params.luckModifiers or #params.luckModifiers == 0 then
		local eff = 0
		if base > 0 then eff = base / (base + K) end
		return math.max(0, eff)
	end

	-- copy and sort modifiers by priority (ascending)
	local mods = {}
	for _, m in ipairs(params.luckModifiers) do
		table.insert(mods, m)
	end
	table.sort(mods, function(a, b)
		return (a.priority or 0) < (b.priority or 0)
	end)

	-- accumulate according to semantics:
	-- rawLuck = (base + sumFixed) * (1 + sumAdditive) * productMultiplicative
	local sumFixed = 0
	local sumAdditive = 0 -- we'll add to 1 later
	local productMultiplicative = 1

	-- track highest-priority override (applied last)
	local overrideValue = nil

	for _, modifier in ipairs(mods) do
		if (not modifier.filter) or modifier.filter(params) then
			local t = modifier.type
			local v = modifier.value or 0
			if t == "fixed" then
				sumFixed = sumFixed + v
			elseif t == "additive" then
				sumAdditive = sumAdditive + v
			elseif t == "multiplicative" then
				productMultiplicative = productMultiplicative
					* (v ~= 0 and v or 1)
			elseif t == "override" then
				-- record override; because mods are sorted by priority,
				-- latter (higher priority) overrides will replace earlier ones
				overrideValue = v
			else
				-- tolerate older/alternate naming: treat "fixed" synonyms
				if t == "fixed" then sumFixed = sumFixed + v end
			end
		end
	end

	local rawLuck = (base + sumFixed)
		* (1 + sumAdditive)
		* productMultiplicative

	if overrideValue ~= nil then
		-- override applies last and sets rawLuck absolutely
		rawLuck = overrideValue
	end

	-- apply K-curve for diminishing returns (maps rawLuck -> 0..1)
	local eff = 0
	if rawLuck > 0 then eff = rawLuck / (rawLuck + K) end

	return math.max(0, eff)
end

local function _rarityNameOf(artifact)
	local r = artifact.Rarity
	if type(r) == "table" then return r.Name or "Common" end
	return r or "Common"
end

-- Selects an artifact based purely on artifact Chance (ignores rarities)
function ArtifactGenerator._selectArtifact(params: GenerationParams): string
	params = params or {}

	-- override hook
	if params.overrides and params.overrides.overrideArtifact then
		local result = params.overrides.overrideArtifact(params)
		if result then return result end
	end

	-- forcedArtifact shortcut
	if params.forcedArtifact then return params.forcedArtifact end

	-- Build the region pool (this already respects allowedArtifacts / forbiddenArtifacts)
	local poolInfo = ArtifactGenerator._buildRegionLootPool(params)
	local regionArtifacts = poolInfo.pool

	-- Nothing available
	if #regionArtifacts == 0 then
		warn("no artifacts available for this region + filters")
		return nil
	end

	-- If forcedRarity present, filter to that rarity
	if params.forcedRarity then
		local filtered = {}
		for _, a in ipairs(regionArtifacts) do
			if _rarityNameOf(a) == params.forcedRarity then
				table.insert(filtered, a)
			end
		end
		regionArtifacts = filtered
		if #regionArtifacts == 0 then
			warn("no artifacts match forcedRarity", params.forcedRarity)
			return nil
		end
	end

	-- Apply allowedRarities / forbiddenRarities to artifact list (if provided)
	if params.allowedRarities then
		local allowedSet = {}
		for _, r in ipairs(params.allowedRarities) do
			if r then allowedSet[tostring(r)] = true end
		end
		local filtered = {}
		for _, a in ipairs(regionArtifacts) do
			if allowedSet[_rarityNameOf(a)] then table.insert(filtered, a) end
		end
		regionArtifacts = filtered
	end

	if params.forbiddenRarities then
		local forbiddenSet = {}
		for _, r in ipairs(params.forbiddenRarities) do
			if r then forbiddenSet[tostring(r)] = true end
		end
		local filtered = {}
		for _, a in ipairs(regionArtifacts) do
			if not forbiddenSet[_rarityNameOf(a)] then
				table.insert(filtered, a)
			end
		end
		regionArtifacts = filtered
	end

	if #regionArtifacts == 0 then
		warn("no artifacts remain after rarity filtering")
		return nil
	end

	-- Recompute a set of rarities that are actually present *after* filtering.
	local filteredRarityPresent = {}
	for _, a in ipairs(regionArtifacts) do
		filteredRarityPresent[_rarityNameOf(a)] = true
	end

	-- Build lucky set using only rarities that are both 'lucky' and present in the final list
	local luckySet = {}
	for _, r in pairs(Artifacts.Rarities) do
		if (r.Weight or 0) <= 250 and filteredRarityPresent[r.Name] then
			luckySet[r.Name] = true
		end
	end

	-- Calculate luck eff once
	local luckValue = ArtifactGenerator._calculateLuck(params)
	local eff = 0
	if luckValue > 0 then eff = luckValue / (1 + luckValue / 50) end -- same knee as rarity code

	-- Build values & weights arrays, applying:
	-- - params.artifactWeights override per artifact name
	-- - rarityMultipliers (if any) applied based on artifact.Rarity
	-- - lucky buff for artifacts whose rarity is in luckySet
	local values = {}
	local weights = {}
	local rarityOf = {}
	for _, a in ipairs(regionArtifacts) do
		local name = a.Name
		local base = (params.artifactWeights and params.artifactWeights[name])
			or (a.Chance or 0)

		-- Apply rarity multiplier for this artifact's rarity
		local r = _rarityNameOf(a)
		if params.rarityMultipliers and params.rarityMultipliers[r] then
			base = base * params.rarityMultipliers[r]
		end

		-- Clamp non-negative
		if base < 0 then base = 0 end

		table.insert(values, name)
		table.insert(weights, base)
		table.insert(rarityOf, r)
	end

	-- If no luck, just pick with these weights
	local luckEff = ArtifactGenerator._calculateLuck(params) -- 0..1
	if luckEff and luckEff > 0 then
		local maxTransfer = 0.20
		local transferFraction = math.min(luckEff * 0.3, maxTransfer)

		local total = 0
		local luckyTotal = 0
		local nonLuckyTotal = 0
		local luckyIdxs = {}
		local nonLuckyIdxs = {}
		for i, w in ipairs(weights) do
			total = total + w
			local r = rarityOf[i]
			if luckySet[r] then
				luckyTotal = luckyTotal + w
				table.insert(luckyIdxs, i)
			else
				nonLuckyTotal = nonLuckyTotal + w
				table.insert(nonLuckyIdxs, i)
			end
		end

		if nonLuckyTotal > 0 and #luckyIdxs > 0 and total > 0 then
			local massToMove = nonLuckyTotal * transferFraction
			local nonLuckyScale = math.max(0, 1 - transferFraction)
			for _, i in ipairs(nonLuckyIdxs) do
				weights[i] = weights[i] * nonLuckyScale
			end

			local luckyBase = 0
			for _, i in ipairs(luckyIdxs) do
				luckyBase = luckyBase + weights[i]
			end
			if luckyBase <= 0 then
				local per = massToMove / #luckyIdxs
				for _, i in ipairs(luckyIdxs) do
					weights[i] = weights[i] + per
				end
			else
				for _, i in ipairs(luckyIdxs) do
					local share = weights[i] / luckyBase
					weights[i] = weights[i] + (massToMove * share)
				end
			end
		end
	end

	return ArtifactGenerator._weightedRandom(values, weights, params.RNG)
end

--[[
	Generates a modifier for the artifact with override support
]]
function ArtifactGenerator.getModifier(
	artifactName: string,
	params: GenerationParams
): string
	-- Use override if provided
	if params.overrides and params.overrides.overrideModifier then
		local result = params.overrides.overrideModifier(artifactName, params)
		if result then return result end
	end

	-- If forced modifier is specified, use it
	if params.forcedModifier then return params.forcedModifier end

	local ModifiersAvailable = {}
	local modifierWeights = {}

	for _, v in pairs(Artifacts.PrimaryModifiers) do
		table.insert(ModifiersAvailable, v.Name)

		local baseChance = v.Chance
		local chance = baseChance * (params.modifierMultiplier or 1)

		-- Apply custom weights if provided
		if params.modifierWeights and params.modifierWeights[v.Name] then
			chance = params.modifierWeights[v.Name]
		end

		table.insert(modifierWeights, chance)
	end

	-- Filter modifiers if allowed/forbidden lists are provided
	if params.allowedModifiers then
		local allowedSet = {}
		for _, modName in ipairs(params.allowedModifiers) do
			allowedSet[modName] = true
		end

		local filteredModifiers = {}
		local filteredWeights = {}

		for i, modName in ipairs(ModifiersAvailable) do
			if allowedSet[modName] then
				table.insert(filteredModifiers, modName)
				table.insert(filteredWeights, modifierWeights[i])
			end
		end

		ModifiersAvailable = filteredModifiers
		modifierWeights = filteredWeights
	end

	if params.forbiddenModifiers then
		local forbiddenSet = {}
		for _, modName in ipairs(params.forbiddenModifiers) do
			forbiddenSet[modName] = true
		end

		local filteredModifiers = {}
		local filteredWeights = {}

		for i, modName in ipairs(ModifiersAvailable) do
			if not forbiddenSet[modName] then
				table.insert(filteredModifiers, modName)
				table.insert(filteredWeights, modifierWeights[i])
			end
		end

		ModifiersAvailable = filteredModifiers
		modifierWeights = filteredWeights
	end

	-- Use weighted random with RNG support
	local selectedModifier = ArtifactGenerator._weightedRandom(
		ModifiersAvailable,
		modifierWeights,
		params.RNG
	)

	return selectedModifier or Artifacts.PrimaryModifiers.None.Name
end

--[[
	Generates condition multiplier with override support
]]
function ArtifactGenerator.getConditionMultiplier(
	artifactName: string,
	params: GenerationParams?
): number
	-- Use override if provided
	params = params or {}
	if params.overrides and params.overrides.overrideConditionMultiplier then
		local result =
			params.overrides.overrideConditionMultiplier(artifactName, params)
		if result then return result end
	end

	local function random()
		return params.RNG and params.RNG:NextNumber() or math.random()
	end

	local condition = random()
		+ random() / 10
		+ random() / 100
		+ random() / 1000
		+ random() / 10000
		+ random() / 100000

	local conditionValue = condition / 1.11111
	local baseMultiplier = conditionValue * 2.5 -- 2.5 Max Multiplier

	-- Apply min/max constraints
	local minMultiplier = params.minMultiplier or 0
	local maxMultiplier = params.maxMultiplier or 2.5
	local multiplier = math.clamp(baseMultiplier, minMultiplier, maxMultiplier)

	return math.floor(multiplier * 100000 + 0.5) / 100000
end

--[[
	Determines condition based on multiplier with override support
]]
function ArtifactGenerator.getCondition(
	multiplier: number,
	artifactName: string,
	params: GenerationParams?
): string
	-- Use override if provided
	params = params or {}
	if params.overrides and params.overrides.overrideCondition then
		local result =
			params.overrides.overrideCondition(multiplier, artifactName, params)
		if result then return result end
	end

	-- If forced condition is specified, use it
	if params.forcedCondition then return params.forcedCondition end

	for _, cond in pairs(Artifacts.Conditions) do
		if multiplier >= cond.MinValue and multiplier < cond.MaxValue then
			return cond.Name
		end
	end

	return "Worn"
end

--[[
	Selects variant for the artifact with override support
]]
function ArtifactGenerator.getVariant(
	artifactBase: any,
	params: GenerationParams
): string
	-- Use override if provided
	if params.overrides and params.overrides.overrideVariant then
		local result = params.overrides.overrideVariant(artifactBase, params)
		if result then return result end
	end

	-- If forced variant is specified, use it
	if params.forcedVariant then return params.forcedVariant end

	local variants = artifactBase.Variants
	if not variants then return end

	local rand = params.RNG and params.RNG:NextNumber() or math.random()
	local cumulative = 0
	for name, data in variants do
		local chance = data.Chance
		cumulative += chance
		if rand <= cumulative then return name end
	end

	return
end

--[[
	Generates secondary traits for the artifact with override support
]]
function ArtifactGenerator._generateSecondaryTraits(
	artifactName: string,
	params: GenerationParams
): { string }
	-- Use override if provided
	if params.overrides and params.overrides.overrideSecondaryTraits then
		local result =
			params.overrides.overrideSecondaryTraits(artifactName, params)
		if result then return result end
	end

	-- If forced secondary traits are specified, use them
	if params.forcedSecondary then
		return table.clone(params.forcedSecondary)
	end

	local secondary = {}
	local secondaryChances = params.secondaryChances or {}

	-- Ensure Shiny has a default chance if not specified
	if secondaryChances.Shiny == nil then secondaryChances.Shiny = 0.02 end

	for trait, chance in pairs(secondaryChances) do
		local roll = params.RNG and params.RNG:NextNumber() or math.random()
		if roll < chance then table.insert(secondary, trait) end
	end

	return secondary
end

function ArtifactGenerator.getSize(params: GenerationParams?): number
	-- Use override if provided
	params = params or {}

	local function random()
		return params.RNG or Random.new()
	end

	local sizes = getValues(Artifacts.Sizes)
	local weights = map(sizes, function(v)
		return v.Weight
	end)

	local picked = ArtifactGenerator._weightedRandom(
		sizes,
		weights,
		params.RNG or Random.new()
	)

	local actualSize =
		random():NextNumber(picked.sizeRange.Min, picked.sizeRange.Max)

	return actualSize
end

--[[
	Main artifact generation function with validation and override support
]]
function ArtifactGenerator.GenerateArtifact(
	params: GenerationParams
): ArtifactInfo?
	-- Merge with default params
	local fullParams: GenerationParams =
		setmetatable(params, { __index = DEFAULT_PARAMS })
	-- for key, value in pairs(DEFAULT_PARAMS) do
	-- fullParams[key] = if params[key] ~= nil then params[key] else value
	-- end

	local maxAttempts = fullParams.maxGenerationAttempts or 10

	for attempt = 1, maxAttempts do
		-- Select rarity and artifact
		-- Directly select an artifact by artifact Chance (rarities are ignored)
		local selectedArtifact = ArtifactGenerator._selectArtifact(fullParams)
		if not selectedArtifact then
			warn("Failed to select an artifact")
			return nil
		end

		local artifactBase = Artifacts.Data[selectedArtifact]
		if not artifactBase then
			warn("Failed to get artifactBase from", selectedArtifact)
			return nil
		end

		-- Generate artifact properties
		local modifier =
			ArtifactGenerator.getModifier(selectedArtifact, fullParams)
		local Art_Mul = ArtifactGenerator.getConditionMultiplier(
			selectedArtifact,
			fullParams
		)
		local condition = ArtifactGenerator.getCondition(
			Art_Mul,
			selectedArtifact,
			fullParams
		)
		local variant = ArtifactGenerator.getVariant(artifactBase, fullParams)
		local secondary = ArtifactGenerator._generateSecondaryTraits(
			selectedArtifact,
			fullParams
		)

		-- Adjust endurance with override support
		local endurance
		if fullParams.overrides and fullParams.overrides.overrideEndurance then
			endurance = fullParams.overrides.overrideEndurance(
				selectedArtifact,
				modifier,
				Art_Mul,
				fullParams
			)
		else
			-- endurance =
			-- AdjustArtifactEndurance(selectedArtifact, modifier, Art_Mul)
		end

		local size = ArtifactGenerator.getSize(fullParams)

		-- Create final artifact
		local finalArtifact: ArtifactInfo = deepCopy {
			ID = HttpService:GenerateGUID(),
			Name = selectedArtifact,
			Modifier = modifier,
			Condition = condition,
			Variant = variant,
			Secondary = secondary,
			Multiplier = Art_Mul,
			Endurance = endurance,
			Size = size,
		}

		-- Apply post-generation override
		if
			fullParams.overrides and fullParams.overrides.onArtifactGenerated
		then
			finalArtifact = fullParams.overrides.onArtifactGenerated(
				finalArtifact,
				fullParams
			)
		end

		-- Validate artifact if validation hook is provided
		if
			not fullParams.overrides
			or not fullParams.overrides.validateArtifact
			or fullParams.overrides.validateArtifact(finalArtifact, fullParams)
		then
			return finalArtifact
		end

		-- If validation failed and we have attempts left, try again
		if attempt < maxAttempts then
			warn(
				`Artifact generation attempt {attempt} failed validation, retrying...`
			)
		end
	end

	warn("Failed to generate valid artifact after", maxAttempts, "attempts")
	return nil
end

--[[
	Convenience function for creating common luck modifiers
]]
function ArtifactGenerator.CreateLuckModifier(
	type: "additive" | "multiplicative" | "override",
	value: number,
	priority: number,
	filter: ((
		params: GenerationParams
	) -> boolean)?
): LuckModifier
	return {
		type = type,
		value = value,
		priority = priority,
		filter = filter,
	}
end

--[[
	Example usage functions for common scenarios
]]
function ArtifactGenerator.CreateDailyRewardParams(): GenerationParams
	return {
		allowedRarities = { "Common", "Uncommon", "Rare" },
		secondaryChances = { Shiny = 0.05 },
		luckModifiers = {
			ArtifactGenerator.CreateLuckModifier("additive", 10, 1), -- Base daily luck bonus
		},
		maxMultiplier = 1.5, -- Daily rewards are slightly better quality
	}
end

function ArtifactGenerator.CreateBossRewardParams(): GenerationParams
	return {
		forbiddenRarities = { "Common" },
		allowedRarities = { "Uncommon", "Rare", "Epic", "Legendary" },
		secondaryChances = { Shiny = 0.1, BossDrop = 1.0 }, -- Guaranteed boss drop trait
		minMultiplier = 1.0, -- Boss rewards are always good quality
		luckModifiers = {
			ArtifactGenerator.CreateLuckModifier("additive", 25, 1),
			ArtifactGenerator.CreateLuckModifier("multiplicative", 1.5, 2),
		},
	}
end

return ArtifactGenerator
