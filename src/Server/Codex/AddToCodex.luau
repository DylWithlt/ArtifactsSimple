local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local CodexComponent =
	require(ServerScriptService.Server.Player.Components.CodexComponent)
local CodexEntryAdded =
	require(ServerScriptService.Server.Codex.CodexEntryAdded)
return function(player, artifactName)
	if not Artifacts.Data[artifactName] then return end

	local _codex = CodexComponent.get(player)
	_codex[artifactName] = { claimed = true }
	CodexEntryAdded:Fire(player, artifactName)
end
