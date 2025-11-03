local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local DialogueRegistry = require(
	StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue.DialogueRegistry
)
local Net = require(ReplicatedStorage.Packages.Net)
local ShovelMerchantEnabled = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Shovels.ShovelMerchantEnabled
)

return DialogueRegistry.register("Tools", {
	play = function(dialogueManager)
		return {
			text = "Hello. I am shovel guy.",
			action = function(dialogue)
				ShovelMerchantEnabled:set(true)
			end,
		}
	end,
})
