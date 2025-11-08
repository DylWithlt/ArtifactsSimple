local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Passes = require(ReplicatedStorage.Shared.Passes)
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

local function makePriceValue(passId)
	local cost = scope:Value()
	task.spawn(function()
		local _cost = Passes:GetRobuxCostAsync(passId)
		if not _cost then return end

		cost:set(_cost)
	end)
	return cost
end

local cost = makePriceValue(Passes.FromName.VIP.passId)
scope:Hydrate(VIPGui.VIPFrame.BuyButton.Frame.Text) {
	Text = scope:Computed(function(use)
		local _cost = use(cost)
		if not cost then return "???" end
		return FormatWithCommas(_cost)
	end),
}
