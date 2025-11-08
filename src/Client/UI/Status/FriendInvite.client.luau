local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local status = ui.HUD.Status

local scope = Fusion.scoped(Fusion)

local function canSendGameInvite(sendingPlayer)
	local success, canSend = pcall(function()
		return SocialService:CanSendGameInviteAsync(sendingPlayer)
	end)
	return success and canSend
end

local canInvite = canSendGameInvite(player)

scope:Hydrate(status.Invite) {
	Active = true,
	[Fusion.OnEvent("Activated")] = function()
		-- Function to check whether the player can send an invite

		if canInvite then SocialService:PromptGameInvite(player) end
	end,
}

local friendsInServer = useAttribute(scope, player, "FriendsInServer")
scope:Hydrate(status.Invite.Title) {
	Text = scope:Computed(function(use)
		local _friends = use(friendsInServer)
		if not _friends then return "+0%" end

		return `+{_friends * 5}%`
	end),
}
