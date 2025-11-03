local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)
local DialogueManager =
	require(StarterPlayer.StarterPlayerScripts.Client.Dialogue.DialogueManager)
local DialogueRegistry = require(
	StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue.DialogueRegistry
)

local requireDescendants = require(ReplicatedStorage.Vendor.requireDescendants)

requireDescendants(StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue)

CollectionTrack("Dialogue", function(inst)
	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.ActionText = "Talk"
	proximityPrompt.RequiresLineOfSight = false
	proximityPrompt.Parent = inst.PrimaryPart

	local dialogueID = inst:GetAttribute("Name")

	proximityPrompt.Triggered:Connect(function()
		local dialogueData = DialogueRegistry.registry[dialogueID]
		DialogueManager.PlayDialogue(inst, dialogueData or {
			play = function()
				return {
					text = `Err; no dialogue found for dialogueID: {dialogueID}`,
				}
			end,
		})
	end)
end)
