local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Net = require(ReplicatedStorage.Packages.Net)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)
local SellHeldItemRF = Net:RemoteFunction("SellHeldItem")

function SellHeldItemRF.OnServerInvoke(player: Player)
	local character = player.Character
	if not character then return "You don't exist" end

	local tool = character:FindFirstChildWhichIsA("Tool")
	if not tool then return "You're not holding anything." end
	if tool:GetAttribute("Type") ~= "Artifact" then
		return "You're not holding an artifact."
	end
	if tool:GetAttribute("Favorited") then
		return "It seems you care too much about that item to part with it."
	end

	local id = tool:GetAttribute("ID")
	local removed = RemoveItemFromInventory(player, id)
	local value = Artifacts:GetValueFromArtifact(removed.meta)
	GrantGold(player, value)

	return `{tool:GetAttribute("Name") or "Artifact"} sold for {FormatNumber(
		value
	)} Gold`
end
