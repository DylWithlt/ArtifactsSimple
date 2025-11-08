local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GoldValue =
	require(StarterPlayer.StarterPlayerScripts.Client.Gold.GoldValue)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local currencyDisplay = ui.HUD.CurrencyDisplay

local scope = Fusion.scoped(Fusion)

local gold = GoldValue

scope:Hydrate(currencyDisplay.GoldDisplay.CurrencyDisplayAmount) {
	Text = scope:Computed(function(use)
		return FormatWithCommas(use(gold))
	end),
}
