local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GoldValue =
	require(StarterPlayer.StarterPlayerScripts.Client.Gold.GoldValue)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local RebirthData = require(ReplicatedStorage.Shared.RebirthData)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)

local player = Players.LocalPlayer
local ui = player.PlayerGui:WaitForChild("UI")

local rebirthButton = ui.HUD.PageButtons.RebirthButton
local rebirthUI = ui.Pages.Rebirth

local scope = Fusion.scoped(Fusion)

scope:Hydrate(rebirthButton) {
	[Fusion.OnEvent("Activated")] = function()
		PlaySFX("UI click")

		ActivePageValue:set(
			Fusion.peek(ActivePageValue) ~= "Rebirth" and "Rebirth"
		)
	end,
}

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "Rebirth"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)
scope:Hydrate(rebirthUI) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.35, 0.466), use(controlValue))
	end),
}

scope:Hydrate(rebirthUI.CloseButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

local currentRebirth = useAttribute(scope, player, "Rebirths")

local _rebirthData = scope:Computed(function(use)
	local nextRebirth = (use(currentRebirth) or 0) + 1

	return RebirthData.Data[nextRebirth]
end)

scope:Hydrate(rebirthUI.RebirthSafezone.RequirementsFrame.Gold.Bar.BarStat) {
	Text = scope:Computed(function(use)
		local _gold = use(GoldValue)
		local rebirth = use(_rebirthData)
		if not rebirth then return "~" end

		return `{FormatNumber(_gold)} Gold / {FormatNumber(
			rebirth.GoldRequirement
		)} Gold`
	end),
}
scope:Hydrate(rebirthUI.RebirthSafezone.RequirementsFrame.Gold.Bar.BarProgress) {
	Size = scope:Spring(
		scope:Computed(function(use)
			local _gold = use(GoldValue)
			local rebirth = use(_rebirthData)
			if not rebirth then return UDim2.fromScale(0.4, 1) end

			return UDim2.fromScale(
				math.min(1, _gold / rebirth.GoldRequirement),
				1
			)
		end),
		20,
		1
	),
}

local typeIcons = {
	Slots = "rbxassetid://79068356850524",
	Luck = "rbxassetid://73420177502941",
	IncomeBoost = "rbxassetid://138614960041406",
}

scope:Hydrate(rebirthUI.RebirthSafezone.RewardsFrame.RewardsList) {
	[Fusion.Children] = scope:ForValues(
		scope:Computed(function(use)
			local rebirth = use(_rebirthData)
			if not rebirth then return {} end

			return rebirth.Rewards or {}
		end),
		function(use, scope, value)
			local frame =
				rebirthUI.RebirthSafezone.RewardsFrame.RewardsList.RewardTemplate1:Clone()
			table.insert(scope, frame)
			frame.Visible = true

			local icon = typeIcons[value.Type]
			frame.RewardImage.Image = icon

			local rewardText = ""
			if value.Type == "Slots" then
				rewardText = `+{value.Amount}`
			elseif value.Type == "Luck" then
				rewardText = `+{value.Amount * 100}%`
			elseif value.Type == "IncomeBoost" then
				rewardText = `+{value.Amount * 100}%`
			end
			frame.RewardDescription.Text = rewardText

			frame.RewardHeader.Text = value.Type

			return frame
		end
	),
}

scope:Hydrate(rebirthUI.RebirthSafezone.Options.RebirthFree) {
	[Fusion.OnEvent("Activated")] = function()
		local rebirthRequestRE = Net:RemoteEvent("RebirthRequest")
		rebirthRequestRE:FireServer()
	end,
}

-- scope:Observer(_rebirthData):onBind(function()
-- 	print("rebirth data", Fusion.peek(_rebirthData))
-- end)
