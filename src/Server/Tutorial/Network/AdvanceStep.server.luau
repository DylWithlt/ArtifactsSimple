local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AdvanceTutorial =
	require(ServerScriptService.Server.Tutorial.AdvanceTutorial)
local Net = require(ReplicatedStorage.Packages.Net)
local AdvanceStepRE = Net:RemoteEvent("AdvanceStep")

AdvanceStepRE.OnServerEvent:Connect(function(player)
	AdvanceTutorial(player)
end)
