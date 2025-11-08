local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Codes = require(ServerScriptService.Server.Codes.Codes)
local CodesComponent =
	require(ServerScriptService.Server.Player.Components.CodesComponent)
local Net = require(ReplicatedStorage.Packages.Net)
local TryClaimCodeRE = Net:RemoteFunction("TryClaimCode")

function TryClaimCodeRE.OnServerInvoke(player: Player, code: string)
	code = code:lower()
	local codeEntry = Codes.lut[code]
	if not codeEntry then return "No code with that name" end
	local codesComp = CodesComponent.get(player)
	if not codesComp then return "Problem checking your claimed codes..." end
	if codesComp.claimed[code] then return "Code already claimed" end

	codeEntry.process(player)
	codesComp.claimed[code] = true

	return "Code Claimed!"
end
