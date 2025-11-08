local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LocalShovelTracker = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Inventory.LocalShovelTracker
)
local Net = require(ReplicatedStorage.Packages.Net)
local Shovels = require(ReplicatedStorage.Shared.Shovels)
local reduce = require(ReplicatedStorage.Vendor.TableUtil.reduce)
local useContentSize =
	require(ReplicatedStorage.Vendor.FusionUtil.useContentSize)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local scope = Fusion.scoped(Fusion)

local storeUI = ui.Pages.MerchantShovel
scope:Hydrate(storeUI) {
	Visible = scope:Computed(function(use)
		return use(ActivePageValue) == "ShovelMerchant"
	end),
}

scope:Hydrate(storeUI.Close) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

local maxValues = reduce(Shovels.Data, function(acc, value)
	acc.MaxLuck = math.max(acc.MaxLuck, value.Luck)
	acc.MaxPower = math.max(acc.MaxPower, value.Power)
	acc.MaxDamage = math.max(acc.MaxDamage, value.Damage)
	return acc
end, {
	MaxLuck = 0,
	MaxPower = 0,
	MaxDamage = 0,
})

local ownedShovels = scope:Value {}

scope:Hydrate(storeUI.Main.Shovels) {
	CanvasSize = useContentSize(scope, storeUI.Main.Shovels.UIListLayout, 10),
	[Fusion.Children] = scope:ForPairs(
		Shovels.Data,
		function(use, scope, key, value)
			local frame = storeUI.Main.Shovels.Template:Clone()
			table.insert(scope, frame)
			frame.Visible = true
			frame.LayoutOrder = value.Order

			frame.Name = value.Name
			frame.ItemName.Text = value.Name
			frame.Display.Basket.Icon.Image = value.ImageID

			scope:Hydrate(frame.Options.Gold.Frame.Cost) {
				Text = scope:Computed(function(use)
					local _shovel = use(LocalShovelTracker)
					if _shovel and _shovel:GetAttribute("Name") == value.ID then
						return "Equipped"
					end
					if use(ownedShovels)[value.ID] then return "Owned" end

					return FormatWithCommas(value.Price)
				end),
			}

			scope:Hydrate(frame.Options.Gold) {
				[Fusion.OnEvent("Activated")] = function()
					-- attempt purchase
					local _shovel = Fusion.peek(LocalShovelTracker)
					if _shovel and _shovel:GetAttribute("Name") == value.ID then
						return
					end
					-- if Fusion.peek(ownedShovels)[value.ID] then return end

					local PurchaseShovelRE = Net:RemoteEvent("PurchaseShovel")
					PurchaseShovelRE:FireServer(value.ID)
				end,
			}

			-- power
			frame.Stats.power.Bar.Stat.Text = `{value.Power} POWER`
			frame.Stats.power.Bar.BarProgress.Size =
				UDim2.fromScale(value.Power / maxValues.MaxPower, 1)

			-- damage
			frame.Stats.damage.Bar.Stat.Text = `{value.Damage} DAMAGE`
			frame.Stats.damage.Bar.BarProgress.Size =
				UDim2.fromScale(value.Damage / maxValues.MaxDamage, 1)

			-- luck
			frame.Stats.luck.Bar.Stat.Text = `{value.Luck} LUCK`
			frame.Stats.luck.Bar.BarProgress.Size =
				UDim2.fromScale(value.Luck / maxValues.MaxLuck, 1)

			return key, frame
		end
	),
}

local ReplicateShovelDataRE = Net:RemoteEvent("ReplicateShovelDataRE")

ReplicateShovelDataRE.OnClientEvent:Connect(function(owned)
	ownedShovels:set(owned)
end)

-- scope:Hydrate(storeUI.Main.Scroll) {
-- 	CanvasSize = useContentSize(scope, storeUI.Main.Scroll.UIListLayout),
-- }
