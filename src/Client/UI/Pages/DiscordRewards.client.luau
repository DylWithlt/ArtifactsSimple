local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.NotifyPlayer
)
local debounce = require(ReplicatedStorage.Vendor.FnUtil.debounce)

local player = Players.LocalPlayer

local succ, policyOrErr = pcall(function()
	return PolicyService:GetPolicyInfoForPlayerAsync(player)
end)
if not succ then
	warn(policyOrErr)
	return
end

local canInteract =
	table.find(policyOrErr.AllowedExternalLinkReferences, "Discord")

local ui = player.PlayerGui:WaitForChild("UI") :: ScreenGui
local PagesFrame = ui:WaitForChild("Pages") :: Frame

local Rewards = PagesFrame.Rewards

Rewards.ClaimButton.Activated:Connect(debounce(function()
	local CheckDiscordVerifyRF = Net:RemoteFunction("CheckDiscordVerify")

	local status, msg = CheckDiscordVerifyRF:InvokeServer()

	if status then
		NotifyPlayer {
			Message = "Successfully verified!",
			Color = Color3.fromRGB(0, 255, 0),
		}
	else
		NotifyPlayer { Message = msg, Color = Color3.fromRGB(255, 0, 0) }
	end
end))

Rewards.Close.Activated:Connect(function()
	ActivePageValue:set("Rewards")
end)

CollectionTrack("RewardsProximityPrompt", function(inst)
	if not inst:IsA("ProximityPrompt") then return end

	inst.Triggered:Connect(function()
		if not canInteract then
			NotifyPlayer {
				Message = "Sorry, your player policy indicates you can't view these links.",
				Color = Color3.fromRGB(255, 0, 0),
			}
			return
		end

		ActivePageValue:set(
			Fusion.peek(ActivePageValue) ~= "Rewards" and "Rewards"
		)
	end)
end)
