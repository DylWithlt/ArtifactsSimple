local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Janitor = require(ReplicatedStorage.Packages.Janitor)
local StepHandlers =
	require(StarterPlayer.StarterPlayerScripts.Client.Tutorial.StepHandlers)

local TutorialController = {}
local jan = Janitor.new()

function TutorialController.track(step)
	jan:Cleanup()

	-- print("tutorial controller step", step)

	local stepHandler = StepHandlers[step]
	if stepHandler and stepHandler.TrackStep then
		stepHandler.TrackStep(jan)
		-- else
		-- warn("no step handler for step", step)
	end
end

return TutorialController
