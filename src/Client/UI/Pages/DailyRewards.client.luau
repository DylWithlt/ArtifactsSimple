local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local FormatDHMS = require(ReplicatedStorage.Shared.Modules.FormatDHMS)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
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

local now = scope:Value(DateTime.now().UnixTimestamp)
task.spawn(function()
	while task.wait(1) do
		now:set(DateTime.now().UnixTimestamp)
	end
end)

local nextRewardTime = useAttribute(scope, player, "NextRewardTime")
local daysPlayed = useAttribute(scope, player, "DaysPlayed")

scope:Hydrate(ui.Pages.DailyRewards.Main.Top.Timer.Time) {
	Text = scope:Computed(function(use)
		local _rewardTime = use(nextRewardTime)
		if not _rewardTime then return "~" end
		local diff = _rewardTime - use(now)

		return FormatDHMS(diff)
	end),
}

local claimedDays = scope:Value {}

local ReplicateDailyRewardClaimedRE =
	Net:RemoteEvent("ReplicateDailyRewardClaim")
ReplicateDailyRewardClaimedRE.OnClientEvent:Connect(function(_claimed)
	claimedDays:set(_claimed)
	print("_claimed")
end)

local daylist = ui.Pages.DailyRewards.Main.DayList

local function trackDayFrame(dayFrame, dayReq)
	scope:Hydrate(dayFrame.ClaimButton) {
		Visible = scope:Computed(function(use)
			local _daysPlayed = use(daysPlayed)
			if not _daysPlayed then return false end

			return _daysPlayed >= dayReq and not use(claimedDays)[`{dayReq}`]
		end),
		[Fusion.OnEvent("Activated")] = function()
			local ClaimDailyRewardRE: RemoteEvent =
				Net:RemoteEvent("RemoteEvent")

			ClaimDailyRewardRE:FireServer(dayReq)
		end,
	}
	scope:Hydrate(dayFrame.ShadowFrame) {
		Visible = scope:Computed(function(use)
			return use(daysPlayed) < dayReq
		end),
	}

	scope:Hydrate(dayFrame.UnclaimableButton.TextLabel) {
		Text = scope:Computed(function(use)
			return if use(claimedDays)[`{dayReq}`] then "Claimed!" else "Locked"
		end),
	}
end

trackDayFrame(daylist.Day_1, 1)
trackDayFrame(daylist.Day_2, 2)
trackDayFrame(daylist.Day_3, 3)
trackDayFrame(daylist.Day_4, 4)
trackDayFrame(daylist.Day_5, 5)
