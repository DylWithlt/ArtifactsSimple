local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local IsKeybind =
	require(StarterPlayer.StarterPlayerScripts.Client.Keybinds.IsKeybind)

local player = Players.LocalPlayer

local function characterAdded(character)
	local hum = character:WaitForChild("Humanoid")
	hum.WalkSpeed = 24
end

player.CharacterAdded:Connect(characterAdded)
if player.Character then characterAdded(player.Character) end

-- local function activateSprint()
-- 	local char = player.Character
-- 	if not char then return end
-- 	local hum = char:FindFirstChildWhichIsA("Humanoid")
-- 	if not hum then return end
-- 	if hum.WalkSpeed == 0 then return end

-- 	TweenService
-- 		:Create(
-- 			workspace.CurrentCamera,
-- 			TweenInfo.new(0.5),
-- 			{ FieldOfView = 100 }
-- 		)
-- 		:Play()
-- 	TweenService:Create(hum, TweenInfo.new(0.1), { WalkSpeed = 32 }):Play()
-- end

-- local function deactivateSprint()
-- 	local char = player.Character
-- 	if not char then return end
-- 	local hum = char:FindFirstChildWhichIsA("Humanoid")
-- 	if not hum then return end

-- 	TweenService
-- 		:Create(
-- 			workspace.CurrentCamera,
-- 			TweenInfo.new(0.5),
-- 			{ FieldOfView = 70 }
-- 		)
-- 		:Play()

-- 	if hum.WalkSpeed ~= 0 then
-- 		TweenService:Create(hum, TweenInfo.new(0.1), { WalkSpeed = 18 }):Play()
-- 	end
-- end

-- UserInputService.InputBegan:Connect(function(inp, gpe)
-- 	if gpe then return end
-- 	if IsKeybind("Sprint", inp) then activateSprint() end
-- end)

-- UserInputService.InputEnded:Connect(function(inp, gpe)
-- 	if gpe then return end
-- 	if IsKeybind("Sprint", inp) then deactivateSprint() end
-- end)

-- local artifactsUI = player.PlayerGui:WaitForChild("ArtifactsUI")
-- local sprintButton = artifactsUI.HUD.Controls.SprintButton

-- sprintButton.InputBegan:Connect(function()
-- 	activateSprint()
-- end)

-- sprintButton.InputEnded:Connect(function()
-- 	deactivateSprint()
-- end)
