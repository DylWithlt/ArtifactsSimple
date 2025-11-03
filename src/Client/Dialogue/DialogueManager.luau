local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local PlayDialogue =
	require(StarterPlayer.StarterPlayerScripts.Client.Dialogue.PlayDialogue)

local DialogueManager = {}
DialogueManager.ActiveDialogue = nil

function DialogueManager.PlayDialogue(
	inst,
	dialogueData: { play: () -> () },
	override: boolean
)
	if DialogueManager.ActiveDialogue then
		if DialogueManager.ActiveDialogue.Parent == nil or override then
			if DialogueManager.ActiveDialogue.jan then
				DialogueManager.ActiveDialogue.jan:Cleanup()
			end
			DialogueManager.ActiveDialogue = nil
		else
			return
		end
	end

	if not dialogueData then return end
	if not dialogueData.play then return end

	local dialogueCtx = dialogueData.play(DialogueManager, inst)

	local dialogue = {
		jan = Janitor.new(),
		dialogueCtx = dialogueCtx,
		inst = inst,
	}
	dialogue.scope = Fusion.scoped(Fusion)
	dialogue.jan:Add(dialogue.scope, "doCleanup")

	PlayDialogue(dialogue)

	DialogueManager.ActiveDialogue = dialogue
end

return DialogueManager
