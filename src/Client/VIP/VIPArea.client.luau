local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)
local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Passes = require(ReplicatedStorage.Shared.Passes)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local player = Players.LocalPlayer

local VIPGui = player.PlayerGui:WaitForChild("VIPGui")

local scope = Fusion.scoped(Fusion)

scope:Hydrate(VIPGui.VIPFrame.BuyButton) {
	[Fusion.OnEvent("Activated")] = function()
		MarketplaceService:PromptGamePassPurchase(
			player,
			Passes.FromName.VIP.passId
		)
	end,
}

local isVIP = useAttribute(scope, player, "VIP")
scope:Observer(isVIP):onBind(function()
	if not Fusion.peek(isVIP) then return end

	for _, v in CollectionService:GetTagged("VIPGuard") do
		v:Destroy()
	end
end)
