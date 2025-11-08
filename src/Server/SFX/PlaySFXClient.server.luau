local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFXSignal = require(ServerScriptService.Server.SFX.PlaySFXSignal)

local PlaySFXRE = Net:RemoteEvent("PlaySFX")

PlaySFXSignal:Connect(function(player: Player, sfxName)
	PlaySFXRE:FireClient(player, sfxName)
end)
