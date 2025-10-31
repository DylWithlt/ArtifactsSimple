local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local currencyDisplay = ui.HUD.CurrencyDisplay

local scope = Fusion.scoped(Fusion)

local gold = scope:Value(0)

scope:Hydrate(currencyDisplay.GoldDisplay.CurrencyDisplayAmount) {
	Text = scope:Computed(function(use)
		return FormatWithCommas(use(gold))
	end),
}

local UpdateGoldDisplayRE = Net:RemoteEvent("UpdateGoldDisplay")
UpdateGoldDisplayRE.OnClientEvent:Connect(function(amount)
	gold:set(amount)
end)
