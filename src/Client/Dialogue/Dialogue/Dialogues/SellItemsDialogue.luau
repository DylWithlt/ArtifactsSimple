local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local DialogueRegistry = require(
	StarterPlayer.StarterPlayerScripts.Client.Dialogue.Dialogue.DialogueRegistry
)
local Net = require(ReplicatedStorage.Packages.Net)

return DialogueRegistry.register("Merchant", {
	play = function(dialogueManager)
		return {
			text = "Hello. I am sell items guy.",
			-- action = function(dialogue)
			-- 	print("open shop perhaps")
			-- end,
			responses = {
				{
					text = "Sell Item In Hand",
					action = function(dialogue)
						local SellHeldItemRF =
							Net:RemoteFunction("SellHeldItem")

						local response = SellHeldItemRF:InvokeServer()

						dialogueManager.PlayDialogue(dialogue.inst, {
							play = function()
								return { text = response }
							end,
						}, true)
					end,
				},
				{
					text = "Sell Inventory",
					action = function(dialogue)
						local SellInventoryRF =
							Net:RemoteFunction("SellInventory")

						local response = SellInventoryRF:InvokeServer()

						dialogueManager.PlayDialogue(dialogue.inst, {
							play = function()
								return { text = response }
							end,
						}, true)
					end,
				},
				{
					text = "Goodbye!",
				},
			},
		}
	end,
})
