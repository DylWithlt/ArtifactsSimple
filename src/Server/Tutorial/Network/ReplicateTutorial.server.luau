local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local TutorialComponent =
	require(ServerScriptService.Server.Player.Components.TutorialComponent)
local TutorialUpdated =
	require(ServerScriptService.Server.Tutorial.TutorialUpdated)

local ReplicateTutorialDataRE = Net:RemoteEvent("ReplicateTutorialData")

local function upd(player)
	local comp = TutorialComponent.get(player)
	if not comp then return end

	ReplicateTutorialDataRE:FireClient(player, comp.data)
end

TutorialComponent.onAdded:Connect(upd)
TutorialUpdated:Connect(upd)
