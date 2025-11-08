local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AddItemToInventory =
	require(ServerScriptService.Server.Inventory.AddItemToInventory)
local AddToCodex = require(ServerScriptService.Server.Codex.AddToCodex)
local ArtifactAddedToInventory = require(
	ServerScriptService.Server.Artifacts.Signals.ArtifactAddedToInventory
)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local CodexComponent =
	require(ServerScriptService.Server.Player.Components.CodexComponent)
local GradientRichText =
	require(ReplicatedStorage.Shared.Modules.GradientRichText)
local GrantArtifactTool =
	require(ServerScriptService.Server.Artifacts.GrantArtifactTool)
local Net = require(ReplicatedStorage.Packages.Net)

local ItemNotificationRE = Net:RemoteEvent("ItemNotification")
local ReceivedMessageRE = Net:RemoteEvent("ReceivedMessage")

return function(player, artifactInfo, isDug: boolean?)
	local entry = {
		ID = HttpService:GenerateGUID(),
		Type = "Artifact",
		meta = artifactInfo,
	}
	AddItemToInventory(player, entry)
	GrantArtifactTool(player, entry)

	local newItem = false
	local _codex = CodexComponent.get(player)
	if _codex and not _codex[artifactInfo.Name] then newItem = true end
	AddToCodex(player, artifactInfo.Name)

	local modifier = ""
	if artifactInfo.Modifier ~= "None" then
		modifier =
			`<font color="##{Artifacts.PrimaryModifiers[artifactInfo.Modifier].Color:ToHex()}">{artifactInfo.Modifier}</font> `
	end

	local conditionColor =
		Artifacts:GetColorFromCondition(artifactInfo.Condition)

	local message =
		`You have obtained a {modifier}<font color="#{conditionColor:ToHex()}">{artifactInfo.Name}</font>`

	ItemNotificationRE:FireClient(player, {
		Message = message,
		Duration = 2,
		NewItem = newItem,
		ItemName = artifactInfo.Name,
	})

	if isDug then
		local rarity = Artifacts.Data[artifactInfo.Name].Rarity

		if
			Artifacts.RarityOrderLUT[rarity]
			<= Artifacts.RarityOrderLUT["Legendary"]
		then
			local _modifier = artifactInfo.Modifier
			local artifactCondition = artifactInfo.Condition
			if not artifactCondition then
				warn("no artifact condition", artifactInfo)
				return
			end

			local odds_string = Artifacts:GetOddsStr(artifactInfo)

			local text: string = GradientRichText(
				`{player.Name} has dug a {rarity} [{artifactCondition} {artifactInfo.Name} ({_modifier})] ({odds_string})!`,
				Artifacts.Rarities[rarity].Gradient
			)

			ReceivedMessageRE:FireAllClients(text)
		end
	end

	ArtifactAddedToInventory:Fire(player, entry)
end
