local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local FormatDHMSColon =
	require(ReplicatedStorage.Shared.Modules.FormatDHMSColon)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.NotifyPlayer
)
local PlaytimeRewardsData =
	require(ReplicatedStorage.Shared.PlaytimeRewardsData)
local Products = require(ReplicatedStorage.Shared.Products.Products)
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)

local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)
local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local Icon = TopBarPlus

local playTimeRewardsIcon = Icon.new()
	:setName("Playtime Rewards")
	:setImage("rbxassetid://89389421576163", "Selected")
	:setImage("rbxassetid://89389421576163", "Deselected")
	:setImageScale(0.8)
	:setLabel("Playtime Rewards")
	:autoDeselect(true)
	:setOrder(-1)

playTimeRewardsIcon.toggled:Connect(function()
	ActivePageValue:set(
		Fusion.peek(ActivePageValue) ~= "PlayTimeRewards" and "PlayTimeRewards"
	)
end)

local scope = Fusion.scoped(Fusion)

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "PlayTimeRewards"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)
scope:Hydrate(ui.Pages.FreeRewards) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.5, 0.55), use(controlValue))
	end),
}

scope:Hydrate(ui.Pages.FreeRewards.CloseButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

local playTime = useAttribute(scope, player, "TimeInGame")
local claimIndex = scope:Value {}
scope:Observer(claimIndex):onBind(function()
	print("ClaimIndex", Fusion.peek(claimIndex))
end)

local highestUnclaimed = scope:Computed(function(use)
	local _claimIndex = use(claimIndex)
	local _playTime = use(playTime) or 1
	for _, entry in PlaytimeRewardsData.Data do
		local entryKey = `{entry.TimeReqInSeconds}`
		if _claimIndex[entryKey] or _playTime >= entry.TimeReqInSeconds then
			continue
		end

		return entryKey
	end

	return nil
end)
scope:Observer(highestUnclaimed):onChange(function()
	playTimeRewardsIcon:notify()
end)

for _, v in ui.Pages.FreeRewards.InfoDisplay.Grid:GetChildren() do
	if not v:IsA("ImageLabel") then continue end

	local entryIndex = tonumber(v.Name)
	local entry = PlaytimeRewardsData.Data[entryIndex]
	if not entry then
		warn(v, entryIndex, entry, "didn't have play time rewards entry")
		continue
	end
	local entryKey = `{entry.TimeReqInSeconds}`

	local isClaimed = scope:Computed(function(use)
		return use(claimIndex)[entryKey]
	end)
	local canClaim = scope:Computed(function(use)
		local _playTime = use(playTime)
		if not _playTime then return false end

		return (entry.TimeReqInSeconds - use(playTime)) <= 0
			and not use(isClaimed)
	end)

	local isHighestUnclaimed = scope:Computed(function(use)
		return use(highestUnclaimed) == entryKey
	end)

	scope:Hydrate(v.ClaimButton) {
		Active = true,
		[Fusion.OnEvent("Activated")] = function()
			print("try claim")
			if Fusion.peek(isHighestUnclaimed) then
				MarketplaceService:PromptProductPurchase(
					player,
					entry.Product.ProductId
				)
				return
			end
			if not Fusion.peek(canClaim) then
				NotifyPlayer {
					Message = "You can't claim this reward!",
				}
				return
			end

			playTimeRewardsIcon:clearNotices()

			local ClaimPlaytimeRewardRE = Net:RemoteEvent("ClaimPlaytimeReward")
			ClaimPlaytimeRewardRE:FireServer(entryKey)
		end,
		Visible = scope:Computed(function(use)
			return use(canClaim) or use(isHighestUnclaimed) or use(isClaimed)
		end),
		Text = scope:Computed(function(use)
			if use(canClaim) then return "CLAIM!" end
			if use(isHighestUnclaimed) then return "SKIP!" end
			if use(isClaimed) then return "CLAIMED" end
			return ""
		end),
		BackgroundColor3 = scope:Computed(function(use)
			if use(canClaim) then return Color3.fromRGB(13, 250, 0) end
			if use(isHighestUnclaimed) then return Color3.fromRGB(0, 0, 0) end
			return Color3.fromRGB(0, 0, 0)
		end),
		TextColor3 = scope:Computed(function(use)
			if use(isHighestUnclaimed) then
				return Color3.fromRGB(255, 255, 255)
			end
			return Color3.fromRGB(4, 255, 0)
		end),
	}

	local timer = v:FindFirstChild("Timer")
	if not timer then
		warn("no timer found in", v:GetFullName())
		return
	end
	scope:Hydrate(timer) {
		Visible = scope:Computed(function(use)
			return not use(isClaimed) and not use(canClaim)
		end),
		Text = scope:Computed(function(use)
			local _playTime = use(playTime)
			if not _playTime then return "00:00:00" end

			return `{FormatDHMSColon(entry.TimeReqInSeconds - _playTime, 2)}`
		end),
	}
end

local UpdatePlaytimeClaimedRE = Net:RemoteEvent("UpdatePlaytimeClaimed")
UpdatePlaytimeClaimedRE.OnClientEvent:Connect(function(claimed)
	claimIndex:set(claimed)
end)

scope:Hydrate(ui.Pages.FreeRewards.SkipAllFrame) {
	[Fusion.OnEvent("Activated")] = function()
		local playTime = Fusion.peek(playTime)

		local canBuyAll = false
		for _, v in PlaytimeRewardsData.Data do
			local key = `{v.TimeReqInSeconds}`
			if v.TimeReqInSeconds > playTime then
				canBuyAll = true
				break
			end
		end

		if not canBuyAll then return end

		MarketplaceService:PromptProductPurchase(
			player,
			Products.fromName.SkipAll.ProductId
		)
	end,
}
