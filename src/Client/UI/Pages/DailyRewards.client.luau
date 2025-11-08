local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)
local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")
local Icon = TopBarPlus

local scope = Fusion.scoped(Fusion)

local dailyRewardsIcon = Icon.new()
	:setName("Daily Rewards")
	:setImage("rbxassetid://89389421576163", "Selected")
	:setImage("rbxassetid://89389421576163", "Deselected")
	:setImageScale(0.8)
	:setLabel("Daily Rewards")
	:autoDeselect(true)
	:setOrder(-1)

dailyRewardsIcon.toggled:Connect(function()
	ActivePageValue:set(
		Fusion.peek(ActivePageValue) ~= "DailyRewards" and "DailyRewards"
	)
end)

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "DailyRewards"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)
scope:Hydrate(ui.Pages.DailyRewards) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.48, 0.39), use(controlValue))
	end),
}

scope:Hydrate(ui.Pages.DailyRewards.CloseButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}
