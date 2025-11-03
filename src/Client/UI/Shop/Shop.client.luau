local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ShopEnabled =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.Shop.ShopEnabled)
local useContentSize =
	require(ReplicatedStorage.Vendor.FusionUtil.useContentSize)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local scope = Fusion.scoped(Fusion)

scope:Hydrate(ui.HUD.PageButtons.StoreButton) {
	[Fusion.OnEvent("Activated")] = function()
		ShopEnabled:set(not Fusion.peek(ShopEnabled))
	end,
}

local storeUI = ui.Pages.Store
scope:Hydrate(storeUI) {
	Visible = ShopEnabled,
}

scope:Hydrate(storeUI.Close) {
	[Fusion.OnEvent("Activated")] = function()
		ShopEnabled:set(false)
	end,
}

local function starterPackSection()
	local sectionUI = storeUI.Main.Scroll.StarterPack
	scope:Hydrate(sectionUI.Options.Robux) {
		[Fusion.OnEvent("Activated")] = function()
			print("buy something")
		end,
	}
end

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

starterPackSection()

scope:Hydrate(storeUI.Main.Scroll) {
	CanvasSize = useContentSize(scope, storeUI.Main.Scroll.UIListLayout),
}

topButtons()
