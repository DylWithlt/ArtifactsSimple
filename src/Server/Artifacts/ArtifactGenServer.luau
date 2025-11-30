local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local GetPlayerShovelData =
	require(ServerScriptService.Server.Shovel.GetPlayerShovelData)
local GetRebirthLuckModifier =
	require(ServerScriptService.Server.Rebirth.GetRebirthLuckModifier)
local filter = require(ReplicatedStorage.Vendor.TableUtil.filter)
local filter_map = require(ReplicatedStorage.Vendor.TableUtil.filter_map)
local getValues = require(ReplicatedStorage.Vendor.TableUtil.getValues)
local ArtifactGenServer = {}

local ForcedArtifacts = {}

function ArtifactGenServer.GenerateArtifactForPlayer(
	player: Player,
	forcedLuck: number?
): ArtifactGen.ArtifactInfo?
	-- local shovelData = tool and Shovels.Data[tool:GetAttribute("Type")]

	-- if not tool or not shovelData then return nil end

	-- local shovelModifier = tool:GetAttribute("Modifier")
	-- local shovelLuck = shovelData.Luck or 0

	-- Check for player-specific forced artifacts
	local forcedArtifact
	if ForcedArtifacts[player] then
		forcedArtifact = ForcedArtifacts[player]
		ForcedArtifacts[player] = nil
	end

	-- Add Obsidian shovel chance to secondary chances
	local secondaryChances = {
		Shiny = 0.02,
	}

	local shovelData = GetPlayerShovelData(player)
	local shovelLuckValue = shovelData.Luck

	local shovelLuckModifiers = {
		ArtifactGen.CreateLuckModifier("fixed", shovelLuckValue, 10, nil), -- apply shovel additive luck (priority 10)
	}

	if player:GetAttribute("VIP") and player.Character then
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances =
			CollectionService:GetTagged("VIPRegion")

		local rcr = workspace:GetPartBoundsInRadius(
			player.Character:GetPivot().Position,
			1,
			params
		)
		if #rcr > 0 then
			table.insert(
				shovelLuckModifiers,
				ArtifactGen.CreateLuckModifier("additive", 0.5)
			)
		end
	end

	if player:GetAttribute("MoreLuck") then
		if shovelData.Order < 9 then
			table.insert(
				shovelLuckModifiers,
				ArtifactGen.CreateLuckModifier("additive", 2)
			)
		else
			table.insert(
				shovelLuckModifiers,
				ArtifactGen.CreateLuckModifier("additive", 1.25)
			)
		end
	end

	if player:GetAttribute("Luck") then
		table.insert(
			shovelLuckModifiers,
			ArtifactGen.CreateLuckModifier("additive", 2, 10)
		)
	end

	table.insert(
		shovelLuckModifiers,
		ArtifactGen.CreateLuckModifier(
			"additive",
			GetRebirthLuckModifier(player)
		)
	)

	local globalLuckLevel = workspace:GetAttribute("LuckLevel")
	if globalLuckLevel then
		table.insert(
			shovelLuckModifiers,
			ArtifactGen.CreateLuckModifier(
				"multiplicative",
				1 + globalLuckLevel * 0.10
			)
		)
	end

	-- max gen
	local allowedRarities = filter_map(
		getValues(Artifacts.Rarities),
		function(v)
			if shovelData.MaxDiggableRarity then
				if
					Artifacts.RarityOrderLUT[v.Name]
					< shovelData.MaxDiggableRarity
				then
					return
				end
			end

			return v.Name
		end
	)

	print("allowed rarities", allowedRarities)

	local params: ArtifactGen.GenerationParams = {
		-- region = region,
		-- luckValue = 0, -- other global base luck can still exist
		luckModifiers = shovelLuckModifiers,
		forcedArtifact = forcedArtifact,
		allowedRarities = allowedRarities,
		-- modifierMultiplier = shovelModifier == "Modified" and 2 or 1,
		secondaryChances = secondaryChances,
	}

	local artifact = ArtifactGen.GenerateArtifact(params)
	return artifact
end

-- Keep the ForceArtifact function for legacy support
function ArtifactGenServer.ForceArtifact(player: Player, itemName: string)
	ForcedArtifacts[player] = itemName
end

return ArtifactGenServer
