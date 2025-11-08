local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local DialogueRegistry = require(
	StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue.DialogueRegistry
)

return DialogueRegistry.register("Shop", {
	play = function(dialogueManager)
		return {
			text = "Hello. I am shop guy.",
			action = function(dialogue)
				ActivePageValue:set("Shop")
			end,
		}
	end,
})
