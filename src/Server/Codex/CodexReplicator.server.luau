local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CodexComponent =
	require(ServerScriptService.Server.Player.Components.CodexComponent)
local CodexEntryAdded =
	require(ServerScriptService.Server.Codex.CodexEntryAdded)
local Net = require(ReplicatedStorage.Packages.Net)

local UpdateCodexRE = Net:RemoteEvent("UpdateCodex")

local function upd(player: Player)
	print("update codex")
	local _codex = CodexComponent.get(player)
	if not _codex then return end

	UpdateCodexRE:FireClient(player, _codex)
end

CodexComponent.onAdded:Connect(upd)
CodexEntryAdded:Connect(upd)
