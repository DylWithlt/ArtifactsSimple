local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)

local player = Players.LocalPlayer

return function(dialogue)
	local billboard = ReplicatedStorage.Assets.UI.DialogueBillboard:Clone()
	dialogue.jan:Add(billboard)
	billboard.Parent = dialogue.inst
	billboard.TextLabel.Text = ""

	local dialogueCtx = dialogue.dialogueCtx

	dialogue.jan:Add(task.spawn(function()
		local text = dialogueCtx.text or "text not implemented yet"
		local textLen = text:len()
		for i = 1, textLen do
			billboard.TextLabel.Text = text:sub(1, i)
			PlaySFX("Typewriter")

			local l = text:sub(i, i)
			if l == "." or l == "?" or l == "!" or l == ";" or l == ":" then
				task.wait(0.3)
			elseif l == " " or l == "," then
				task.wait(0.03)
			else
				task.wait(0.02)
			end
		end
		if dialogueCtx.action then dialogueCtx.action() end

		-- new billboard
		if dialogueCtx.responses then
			local responsesBillboard = dialogue.jan:Add(
				ReplicatedStorage.Assets.UI.DialogueOptions:Clone()
			)

			local scope = dialogue.scope
			scope:Hydrate(responsesBillboard.DialogueOptions) {
				[Fusion.Children] = scope:ForPairs(
					dialogueCtx.responses,
					function(use, scope, key, value)
						local frame =
							responsesBillboard.DialogueOptions.Template:Clone()
						frame.Visible = true
						frame.LayoutOrder = key
						table.insert(scope, frame)

						frame.ChoiceNumber.Text = `{key}#`
						frame.TextLabel.Text = value.text or ""
						frame.Name = "Template"

						scope:Hydrate(frame) {
							[Fusion.OnEvent("Activated")] = function()
								if value.action then value.action(dialogue) end
								dialogue.jan:Cleanup()
							end,
						}

						return key, frame
					end
				),
			}

			responsesBillboard.Adornee = dialogue.inst
			responsesBillboard.Parent = player.PlayerGui
		else
			task.wait(1)
			billboard:Destroy()
		end
	end))
end
