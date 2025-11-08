local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Net = require(ReplicatedStorage.Packages.Net)
local TutorialController = require(
	StarterPlayer.StarterPlayerScripts.Client.Tutorial.TutorialController
)
local ReplicateTutorialDataRE = Net:RemoteEvent("ReplicateTutorialData")

ReplicateTutorialDataRE.OnClientEvent:Connect(function(tutorialData)
	print("tutorial recv", tutorialData)
	TutorialController.track(tutorialData.step)
end)
