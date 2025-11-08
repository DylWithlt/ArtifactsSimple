local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)

local PlaySFXRE = Net:RemoteEvent("PlaySFX")

PlaySFXRE.OnClientEvent:Connect(function(sfxName)
	PlaySFX(sfxName)
end)
