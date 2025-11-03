local GuiService = game:GetService("GuiService")
local StarterPlayer = game:GetService("StarterPlayer")

local Keybinds =
	require(StarterPlayer.StarterPlayerScripts.Client.Keybinds.Keybinds)

local consoleButtons = {
	Enum.KeyCode.ButtonA,
	Enum.KeyCode.ButtonB,
	Enum.KeyCode.ButtonX,
	Enum.KeyCode.ButtonY,

	-- Bumpers / Triggers
	Enum.KeyCode.ButtonL1,
	Enum.KeyCode.ButtonR1,
	Enum.KeyCode.ButtonL2,
	Enum.KeyCode.ButtonR2,
	Enum.KeyCode.ButtonL3,
	Enum.KeyCode.ButtonR3,

	-- D-Pad
	Enum.KeyCode.DPadUp,
	Enum.KeyCode.DPadDown,
	Enum.KeyCode.DPadLeft,
	Enum.KeyCode.DPadRight,
}

return function(keybindId: string, inputObj): boolean
	local keybindButtons = Keybinds[keybindId]
	if not keybindButtons then return false end

	for _, v: EnumItem in keybindButtons do
		if inputObj.UserInputType == v or inputObj.KeyCode == v then
			if
				not table.find(consoleButtons, v)
				and GuiService:IsTenFootInterface()
			then
				continue
			end
			return true
		end
	end

	return false
end
