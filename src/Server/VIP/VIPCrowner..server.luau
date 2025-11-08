local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local weldBetween = require(ReplicatedStorage.Vendor.weldBetween)

local crownAsset = ReplicatedStorage.Assets.VFX.VIPCrown

local function updateVIPCrown(character, isVIP)
	local crown = character:FindFirstChild("VIPCrown")
	if crown and isVIP then return end
	if crown and not isVIP then crown:Destroy() end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if crown then return end
	if not isVIP then return end

	local newCrown = crownAsset:Clone()
	newCrown:PivotTo(root.CFrame * CFrame.new(0, 2, 0))
	weldBetween(newCrown, root)
	newCrown.Parent = character
end

local function onCharacterAdded(player, character)
	player:GetAttributeChangedSignal("VIP"):Connect(function()
		updateVIPCrown(character, player:GetAttribute("VIP"))
	end)
	updateVIPCrown(character, player:GetAttribute("VIP"))
end

local function onPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then onCharacterAdded(player, player.Character) end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end
