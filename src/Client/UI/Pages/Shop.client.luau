local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatDHMSColon =
	require(ReplicatedStorage.Shared.Modules.FormatDHMSColon)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GetInfinitePass =
	require(ReplicatedStorage.Shared.InfinitePass.GetInfinitePass)
local Gold = require(ReplicatedStorage.Shared.Gold)
local GoldValue =
	require(StarterPlayer.StarterPlayerScripts.Client.Gold.GoldValue)
local Net = require(ReplicatedStorage.Packages.Net)
local Passes = require(ReplicatedStorage.Shared.Passes)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local Products = require(ReplicatedStorage.Shared.Products.Products)
local ServerLuckData = require(ReplicatedStorage.Shared.Products.ServerLuckData)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useContentSize =
	require(ReplicatedStorage.Vendor.FusionUtil.useContentSize)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local scope = Fusion.scoped(Fusion)

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "Shop"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)

local storeUI = ui.Pages.Store
scope:Hydrate(storeUI) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.5, 0.6), use(controlValue))
	end),
}

scope:Hydrate(ui.HUD.PageButtons.StoreButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(Fusion.peek(ActivePageValue) ~= "Shop" and "Shop")
		PlaySFX("UI click")
	end,
}

scope:Hydrate(storeUI.Close) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

local function jumpToBanner(target)
	local targetFrame = storeUI.Main.Scroll:FindFirstChild(target)
	if not targetFrame then return end

	local y = storeUI.Main.Scroll.CanvasPosition.Y
		+ targetFrame.AbsolutePosition.Y
		- storeUI.Main.Scroll.AbsolutePosition.Y

	TweenService:Create(
		storeUI.Main.Scroll,
		TweenInfo.new(0.5),
		{ CanvasPosition = Vector2.new(0, y) }
	):Play()
end

local function topButtons()
	local buttons = storeUI.Main.SectionScrollButtons
	scope:Hydrate(buttons.Boosts) {
		[Fusion.OnEvent("Activated")] = function()
			jumpToBanner("Potions")
		end,
	}
	scope:Hydrate(buttons.LimitedTimeBanner) {
		[Fusion.OnEvent("Activated")] = function()
			jumpToBanner("LimitedTimeBanner")
		end,
	}
	scope:Hydrate(buttons.StarterPack) {
		[Fusion.OnEvent("Activated")] = function()
			jumpToBanner("StarterPack")
		end,
	}
	scope:Hydrate(buttons.Gamepasses) {
		[Fusion.OnEvent("Activated")] = function()
			jumpToBanner("Gamepasses")
		end,
	}
end

scope:Hydrate(storeUI.Main.Scroll) {
	CanvasSize = useContentSize(scope, storeUI.Main.Scroll.UIListLayout),
}

topButtons()

local t = scope:Value(DateTime.now().UnixTimestamp)
task.spawn(function()
	while task.wait(0.1) do
		t:set(DateTime.now().UnixTimestamp)
	end
end)

local function starterPackSection()
	local sectionUI = storeUI.Main.Scroll.StarterPack
	scope:Hydrate(sectionUI.Options.Robux) {
		[Fusion.OnEvent("Activated")] = function()
			print("buy something")
		end,
	}
end

local function serverLuckSection()
	local sectionUI: any = storeUI.Main.Scroll.ServerLuck

	local currentLuckLevel = useAttribute(scope, workspace, "LuckLevel")
	local timeLeft = useAttribute(scope, workspace, "LuckTimer")

	scope:Hydrate(sectionUI.Container.ClaimInfo.Timer) {
		Text = scope:Computed(function(use)
			return FormatDHMSColon(use(timeLeft) or 0, 2)
		end),
	}

	scope:Hydrate(sectionUI.Container.LuckCount) {
		Text = scope:Computed(function(use)
			local luckLevel = use(currentLuckLevel) or 0
			if luckLevel >= 3 then
				return `🍀 <font color="#00DD03">x8</font> 🍀`
			end
			return `{2 ^ luckLevel}x → <font color="#00DD03">{2 ^ (luckLevel + 1)}x</font>`
		end),
	}

	-- local luckProduct = scope:Value()
	local robuxCost = scope:Value()
	scope:Observer(currentLuckLevel):onBind(function()
		task.spawn(function()
			local productId = ServerLuckData:GetLuckProduct()
			if not productId then
				robuxCost:set(nil)
				return
			end
			local cost = Products:GetRobuxCostAsync(productId)
			if not cost then return end

			robuxCost:set(cost)
		end)
	end)

	scope:Hydrate(sectionUI.Container.PurchaseLuck) {
		[Fusion.OnEvent("Activated")] = function()
			local productId = ServerLuckData:GetLuckProduct()
			if not productId then return end

			MarketplaceService:PromptProductPurchase(player, productId)
		end,
	}

	scope:Hydrate(sectionUI.Container.PurchaseLuck.Frame.TextLabel) {
		Text = scope:Computed(function(use)
			local cost = use(robuxCost)
			if not cost then return "SOLD OUT" end

			return FormatWithCommas(cost)
		end),
	}

	local extendDurationRobuxCost = scope:Value()
	task.spawn(function()
		local cost = Products:GetRobuxCostAsync(
			Products.fromName.ServerLuckTime1.ProductId
		)
		if not cost then return end

		extendDurationRobuxCost:set(cost)
	end)

	scope:Hydrate(sectionUI.Container.ExtendDuration2) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptProductPurchase(
				player,
				Products.fromName.ServerLuckTime1.ProductId
			)
		end,
	}
	scope:Hydrate(sectionUI.Container.ExtendDuration2.Frame.Price) {
		Text = scope:Computed(function(use)
			local cost = use(extendDurationRobuxCost)
			if not cost then return "~" end

			return FormatWithCommas(cost)
		end),
	}
	local extendDurationRobuxCost2 = scope:Value()
	task.spawn(function()
		local cost = Products:GetRobuxCostAsync(
			Products.fromName.ServerLuckTime2.ProductId
		)
		if not cost then return end

		extendDurationRobuxCost2:set(cost)
	end)

	scope:Hydrate(sectionUI.Container.ExtendDuration1) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptProductPurchase(
				player,
				Products.fromName.ServerLuckTime2.ProductId
			)
		end,
	}
	scope:Hydrate(sectionUI.Container.ExtendDuration1.Frame.Price) {
		Text = scope:Computed(function(use)
			local cost = use(extendDurationRobuxCost2)
			if not cost then return "~" end

			return FormatWithCommas(cost)
		end),
	}
end

local function buyGoldSection()
	local sectionUI: any = storeUI.Main.Scroll.GoldSection

	local function hydrateGoldPurchase(frame, productEntry)
		scope:Hydrate(frame.ItemName) {
			Text = scope:Computed(function(use)
				local _gold = use(GoldValue)

				return `{FormatWithCommas(
					Gold.GetGoldPurchaseAmount(productEntry.Amount, _gold)
				)} Gold!`
			end),
		}

		scope:Hydrate(frame.BuyButton) {
			[Fusion.OnEvent("Activated")] = function()
				MarketplaceService:PromptProductPurchase(
					player,
					productEntry.ProductId
				)
			end,
		}

		local robuxValue = scope:Value()
		task.spawn(function()
			local cost = Products:GetRobuxCostAsync(productEntry.ProductId)
			if not cost then return end

			robuxValue:set(cost)
		end)

		scope:Hydrate(frame.BuyButton.Frame.Text) {
			Text = scope:Computed(function(use)
				local _robuxValue = use(robuxValue)
				if not _robuxValue then return "~" end

				return FormatWithCommas(_robuxValue)
			end),
		}
	end

	hydrateGoldPurchase(sectionUI.Gold.Gold1, Products.fromName.Gold1)
	hydrateGoldPurchase(sectionUI.Gold.Gold2, Products.fromName.Gold2)
	hydrateGoldPurchase(sectionUI.Gold.Gold3, Products.fromName.Gold3)
	hydrateGoldPurchase(sectionUI.Gold.Gold4, Products.fromName.Gold4)
	hydrateGoldPurchase(sectionUI.Gold.Gold5, Products.fromName.Gold5)
end

local SECONDS_IN_DAY = 24 * 60 * 60

local function InfinitePassSection()
	local sectionUI: any = storeUI.Main.Scroll.InfinitePass

	local infinitePassIndex = scope:Value(1)

	local ReplicateInfinitePackRE = Net:RemoteEvent("ReplicateInfinitePack")

	ReplicateInfinitePackRE.OnClientEvent:Connect(function(infPack)
		infinitePassIndex:set(infPack.index)
	end)

	local day = scope:Computed(function(use)
		return use(t) // SECONDS_IN_DAY
	end)
	scope:Observer(day):onChange(function()
		infinitePassIndex:set(1)
	end)
	local visiblePasses = scope:Computed(function(use)
		use(day)
		local visible = {}
		local idx = use(infinitePassIndex)
		for i = idx, idx + 6 do
			table.insert(visible, {
				i = i,
				reward = GetInfinitePass(i),
			})
		end
		return visible
	end)

	scope:Hydrate(sectionUI.RefreshTimer) {
		Text = scope:Computed(function(use)
			local now = use(t)
			local endDayTimestamp = ((now // SECONDS_IN_DAY) + 1)
				* SECONDS_IN_DAY
			local diff = endDayTimestamp - now

			return `Refreshes in {FormatDHMSColon(diff, 2)}!`
		end),
	}

	scope:Hydrate(sectionUI.List) {
		[Fusion.Children] = scope:ForValues(
			visiblePasses,
			function(use, scope, value)
				local reward = sectionUI.List.Template:Clone()
				table.insert(scope, reward)
				local arrowTemplate = sectionUI.List.ArrowTemplate:Clone()
				table.insert(scope, arrowTemplate)

				reward.Visible = true
				reward.LayoutOrder = value.i
				arrowTemplate.Visible = true
				arrowTemplate.LayoutOrder = value.i

				local labelType = "FREE"
				local pattern_idx = (value.i - 1) % 6
				local nthGroup = (value.i - 1) // 6
				local idxIncrement = if pattern_idx == 1 then 1 else 2
				local nthRobux = 2 * nthGroup + idxIncrement
				local robuxTier = math.min(6, nthRobux)
				local product = Products.fromName[`InfinitePack{robuxTier}`]

				if pattern_idx == 1 or pattern_idx == 5 then
					labelType = "Robux"
				end

				if value.i == use(infinitePassIndex) then
					scope:Hydrate(reward.ClaimButton) {
						[Fusion.OnEvent("Activated")] = function()
							if labelType == "Robux" then
								print("prompt purchase here")
								MarketplaceService:PromptProductPurchase(
									player,
									product.ProductId
								)
								return
							end

							infinitePassIndex:set(
								Fusion.peek(infinitePassIndex) + 1
							)
							PlaySFX("Money Gain")

							local ClaimInfinitePackRE =
								Net:RemoteEvent("ClaimInfinitePack")
							ClaimInfinitePackRE:FireServer(value.i)
						end,
					}
				end

				local robuxValue = scope:Value()
				table.insert(
					scope,
					task.spawn(function()
						local cost =
							Products:GetRobuxCostAsync(product.ProductId)
						if not cost then return end

						robuxValue:set(cost)
					end)
				)

				scope:Hydrate(reward.ClaimButton.TextLabel) {
					Text = scope:Computed(function(use)
						if labelType == "FREE" then return "FREE" end
						local _cost = use(robuxValue)
						if not _cost then return "Loading..." end
						return FormatWithCommas(_cost)
					end),
				}

				if labelType == "Robux" then
					reward.ClaimButton.RobuxLabel.Visible = true
				end

				local rewardText = value.reward.Type
				if value.reward.Type == "Gold" then
					rewardText = `{FormatNumber(value.reward.Amount)} Gold`
				elseif value.reward.Type == "Artifact" then
					local artifactInfo = Artifacts.Data[value.reward.meta.Name]
					if artifactInfo then
						rewardText = `{artifactInfo.Rarity} Artifact`
					end
				end
				reward.Template.Inner.Keybind.Text = rewardText

				local rewardIcon = reward.Template.Inner.Icon.Image
				if value.reward.Type == "Gold" then
					rewardIcon = "rbxassetid://122301652579107"
				elseif value.reward.Type == "Artifact" then
					local artifactInfo = Artifacts.Data[value.reward.meta.Name]
					if artifactInfo then rewardIcon = artifactInfo.ImageID end
				end
				reward.Template.Inner.Icon.Image = rewardIcon

				return {
					reward,
					arrowTemplate,
				}
			end
		),
	}
end

local function makeProductPriceValue(productId)
	local cost = scope:Value()
	task.spawn(function()
		local _cost = Products:GetRobuxCostAsync(productId)
		if not _cost then return end

		cost:set(_cost)
	end)
	return cost
end

local function potions()
	local sectionUI = storeUI.Main.Scroll.Boosts.ExperienceBoosts

	local luckPrice =
		makeProductPriceValue(Products.fromName.LuckPotion.ProductId)
	scope:Hydrate(sectionUI.LuckPotion.Robux) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptProductPurchase(
				player,
				Products.fromName.LuckPotion.ProductId
			)
		end,
	}
	scope:Hydrate(sectionUI.LuckPotion.Robux.Frame.Text) {
		Text = scope:Computed(function(use)
			local cost = use(luckPrice)
			if not cost then return "???" end

			return `{FormatWithCommas(cost)}`
		end),
	}

	local goldPrice =
		makeProductPriceValue(Products.fromName.IncomePotion.ProductId)
	scope:Hydrate(sectionUI.GoldPotion.Robux) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptProductPurchase(
				player,
				Products.fromName.IncomePotion.ProductId
			)
		end,
	}
	scope:Hydrate(sectionUI.GoldPotion.Robux.Frame.Text) {
		Text = scope:Computed(function(use)
			local cost = use(goldPrice)
			if not cost then return "???" end

			return `{FormatWithCommas(cost)}`
		end),
	}

	local autoDigPrice =
		makeProductPriceValue(Products.fromName.LuckPotion.ProductId)
	scope:Hydrate(sectionUI.AutoDigPotion.Robux) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptProductPurchase(
				player,
				Products.fromName.AutoDigPotion.ProductId
			)
		end,
	}
	scope:Hydrate(sectionUI.AutoDigPotion.Robux.Frame.Text) {
		Text = scope:Computed(function(use)
			local cost = use(autoDigPrice)
			if not cost then return "???" end

			return `{FormatWithCommas(cost)}`
		end),
	}
end

local function gamepassSection()
	local sectionUI = storeUI.Main.Scroll.Passes

	local function makePriceValue(passId)
		local cost = scope:Value()
		task.spawn(function()
			local _cost = Passes:GetRobuxCostAsync(passId)
			if not _cost then return end

			cost:set(_cost)
		end)
		return cost
	end

	local function hydrateCost(frame, passId)
		local val = makePriceValue(passId)
		scope:Hydrate(frame) {
			Text = scope:Computed(function(use)
				local cost = use(val)
				if not cost then return "???" end

				return `{FormatWithCommas(cost)}`
			end),
		}
	end

	scope:Hydrate(sectionUI.VIP.BuyButton) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptGamePassPurchase(
				player,
				Passes.FromName.VIP.passId
			)
		end,
	}
	hydrateCost(sectionUI.VIP.BuyButton.Frame.Text, Passes.FromName.VIP.passId)

	scope:Hydrate(sectionUI.AutoDig.BuyButton) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptGamePassPurchase(
				player,
				Passes.FromName.PermanentAutoDig.passId
			)
		end,
	}
	hydrateCost(
		sectionUI.AutoDig.BuyButton.Frame.Text,
		Passes.FromName.PermanentAutoDig.passId
	)

	scope:Hydrate(sectionUI.AutoSell.BuyButton) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptGamePassPurchase(
				player,
				Passes.FromName.AutoSell.passId
			)
		end,
	}
	hydrateCost(
		sectionUI.AutoSell.BuyButton.Frame.Text,
		Passes.FromName.AutoSell.passId
	)

	scope:Hydrate(sectionUI.MoreIncome.BuyButton) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptGamePassPurchase(
				player,
				Passes.FromName["50PercentIncomeBoost"].passId
			)
		end,
	}
	hydrateCost(
		sectionUI.MoreIncome.BuyButton.Frame.Text,
		Passes.FromName["50PercentIncomeBoost"].passId
	)

	scope:Hydrate(sectionUI.MoreLuck.BuyButton) {
		[Fusion.OnEvent("Activated")] = function()
			MarketplaceService:PromptGamePassPurchase(
				player,
				Passes.FromName.MoreLuck.passId
			)
		end,
	}
	hydrateCost(
		sectionUI.MoreLuck.BuyButton.Frame.Text,
		Passes.FromName["MoreLuck"].passId
	)
end

local function starterPack()
	local scroll = storeUI.Main.Scroll

	local highestTier = scope:Value(0)
	local expirationTime = scope:Value(0)

	local UpdateStarterPackRE = Net:RemoteEvent("UpdateStarterPack")
	UpdateStarterPackRE.OnClientEvent:Connect(function(data)
		highestTier:set(data.highestTierPurchased)
		expirationTime:set(data.expirationTime)
	end)

	local activePack = scope:Computed(function(use)
		if use(t) > use(expirationTime) then return nil end

		if use(highestTier) == 0 then
			return "StarterPack"
		elseif use(highestTier) == 1 then
			return "MegaPack"
		elseif use(highestTier) == 2 then
			return "LegendaryPack"
		else
			return nil
		end
	end)

	scope:Hydrate(scroll.StarterPack) {
		Visible = scope:Computed(function(use)
			return use(activePack) == "StarterPack"
		end),
	}
	scope:Hydrate(scroll.MegaPack) {
		Visible = scope:Computed(function(use)
			return use(activePack) == "MegaPack"
		end),
	}
	scope:Hydrate(scroll.LegendaryPack) {
		Visible = scope:Computed(function(use)
			return use(activePack) == "LegendaryPack"
		end),
	}

	local function hydrateTimer(packFrame)
		scope:Hydrate(packFrame.ClaimInfo.Timer) {
			Text = scope:Computed(function(use)
				return FormatDHMSColon(use(expirationTime) - use(t), 2)
			end),
		}
	end
	hydrateTimer(scroll.StarterPack)
	hydrateTimer(scroll.MegaPack)
	hydrateTimer(scroll.LegendaryPack)

	local function hydratePurchase(frame, productId)
		local cost = makeProductPriceValue(productId)

		scope:Hydrate(frame.Options.Robux) {
			[Fusion.OnEvent("Activated")] = function()
				MarketplaceService:PromptProductPurchase(player, productId)
			end,
		}
		scope:Hydrate(frame.Options.Robux.Frame.Text) {
			Text = scope:Computed(function(use)
				local _cost = use(cost)
				if not _cost then return "???" end
				return FormatWithCommas(_cost)
			end),
		}
	end

	hydratePurchase(
		scroll.StarterPack,
		Products.fromName.StarterPack1.ProductId
	)
	hydratePurchase(scroll.MegaPack, Products.fromName.StarterPack2.ProductId)
	hydratePurchase(
		scroll.LegendaryPack,
		Products.fromName.StarterPack3.ProductId
	)
end

starterPackSection()
serverLuckSection()
buyGoldSection()
InfinitePassSection()
potions()
gamepassSection()
starterPack()
