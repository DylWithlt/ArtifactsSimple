local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local FormatDHMSColon =
	require(ReplicatedStorage.Shared.Modules.FormatDHMSColon)
local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local Products = require(ReplicatedStorage.Shared.Products.Products)

local player = Players.LocalPlayer
local ui = player.PlayerGui:WaitForChild("UI")

local wheelUI = ui.Pages.SpinWheel

local scope = Fusion.scoped(Fusion)

local rng = Random.new()

local isSpinning = false

local function easeOutCubic(s)
	-- s in [0,1] -> ease-out cubic: derivative at 1 is 0 (smooth stop)
	return 1 - (1 - s) * (1 - s) * (1 - s)
end

--gpt
local function spinWheel(res)
	if isSpinning then return end
	isSpinning = true

	-- pick sector (1..6)
	local sectorSize = 360 / 6
	local targetAngle = (res * sectorSize) % 360

	-- normalized start rotation
	local startRotation = wheelUI.WheelZone.Rotation % 360

	-- Make this dramatic: more spins looks better
	local fullRotations = 20 + rng:NextInteger(0, 20)

	-- compute positive sweep so we always rotate forward to the chosen sector
	local sweep = fullRotations * 360 + ((targetAngle - startRotation) % 360)

	-- duration: tune to taste (longer = slower settle). Use some randomness to vary feel.
	local duration = 4 + rng:NextNumber(0, 3) -- 9..12s typical

	-- wobble parameters (micro-oscillation near the end)
	local wobbleAmp = 4 -- degrees peak amplitude (tweak: 1..6)
	local wobbleCycles = 3 -- an integer number of cycles so wobble(0)=wobble(1)=0

	local elapsed = 0
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		elapsed = elapsed + dt
		local s = math.clamp(elapsed / duration, 0, 1)

		-- main eased progress (monotonic from 0 to 1; stops smoothly)
		local main = easeOutCubic(s)

		-- damped wobble that is zero at s=0 and s=1
		-- sin(pi * cycles * (1 - s)) is zero for s=0 and s=1 when cycles is integer.
		-- Multiply by (1 - s) to damp it toward the end (smaller amplitude when s~1).
		local wobble = 0
		if s < 1 then
			wobble = wobbleAmp
				* math.sin(math.pi * wobbleCycles * (1 - s))
				* (1 - s)
		end

		local angle = sweep * main + wobble
		wheelUI.WheelZone.Rotation = startRotation + angle

		if s >= 1 then
			conn:Disconnect()
			-- final exact snap (wobble is zero at s=1 so this won't jump)
			wheelUI.WheelZone.Rotation = startRotation + sweep
			isSpinning = false
		end
	end)
end

scope:Hydrate(wheelUI) {
	Visible = scope:Computed(function(use)
		return use(ActivePageValue) == "SpinWheel"
	end),
}
scope:Hydrate(wheelUI.Close) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

scope:Hydrate(wheelUI.BuyButtons.GoldSpinButton) {
	[Fusion.OnEvent("Activated")] = function()
		if isSpinning then return end
		local RequestSpinRF = Net:RemoteFunction("RequestSpin")
		local res = RequestSpinRF:InvokeServer()
		if not res then return end

		spinWheel(res)
	end,
}

local spinCost = scope:Value()
task.spawn(function()
	local cost = Products:GetRobuxCostAsync(Products.fromName.Spin.ProductId)
	if not cost then return end
	spinCost:set(cost)
end)

scope:Hydrate(wheelUI.BuyButtons.RobuxSpinButton.Main.Frame.TextLabel) {
	Text = scope:Computed(function(use)
		local cost = use(spinCost)
		if not cost then return "???" end
		return `{FormatWithCommas(cost)}`
	end),
}

scope:Hydrate(wheelUI.BuyButtons.RobuxSpinButton) {
	[Fusion.OnEvent("Activated")] = function()
		MarketplaceService:PromptProductPurchase(
			player,
			Products.fromName.Spin.ProductId
		)
	end,
}

local spins = scope:Value(0)

local UpdateSpinWheelRE = Net:RemoteEvent("UpdateSpinWheelRE")

UpdateSpinWheelRE.OnClientEvent:Connect(function(wheelInfo)
	spins:set(wheelInfo.spins)
end)

scope:Hydrate(wheelUI.BuyButtons.GoldSpinButton.Main.Title) {
	Text = scope:Computed(function(use)
		return `Spins: {use(spins)}`
	end),
}

local now = scope:Value(DateTime.now().UnixTimestamp)
task.spawn(function()
	while task.wait(1) do
		now:set(DateTime.now().UnixTimestamp)
	end
end)

local SECONDS_IN_DAY = 24 * 60 * 60
scope:Hydrate(wheelUI.ChanceLabel) {
	Text = scope:Computed(function(use)
		local resetTime = ((DateTime.now().UnixTimestamp // SECONDS_IN_DAY) + 1)
			* SECONDS_IN_DAY

		return `NEXT FREE SPIN IN {FormatDHMSColon(resetTime - use(now), 2)}`
	end),
}

local chancesShowing = scope:Value(false)

scope:Hydrate(wheelUI.BuyButtons.GoldSpinButton.Main.OddsButton) {
	[Fusion.OnEvent("Activated")] = function()
		chancesShowing:set(not Fusion.peek(chancesShowing))
	end,
}

scope:Hydrate(wheelUI.WheelZone.Segment1.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
scope:Hydrate(wheelUI.WheelZone.Segment2.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
scope:Hydrate(wheelUI.WheelZone.Segment3.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
scope:Hydrate(wheelUI.WheelZone.Segment4.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
scope:Hydrate(wheelUI.WheelZone.Segment5.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
scope:Hydrate(wheelUI.WheelZone.Segment6.RewardImage.ChanceLabel) {
	Visible = chancesShowing,
}
