local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local DialogueRegistry = require(
	StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue.DialogueRegistry
)
local Net = require(ReplicatedStorage.Packages.Net)
local ShopEnabled =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.Shop.ShopEnabled)
local ShovelMerchantEnabled = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Shovels.ShovelMerchantEnabled
)

return DialogueRegistry.register("Shop", {
	play = function(dialogueManager)
		return {
			text = "Hello. I am shop guy.",
			action = function(dialogue)
				ShopEnabled:set(true)
			end,
		}
	end,
})
