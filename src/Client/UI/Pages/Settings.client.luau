local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local SoundService = game:GetService("SoundService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.NotifyPlayer
)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useContentSize =
	require(ReplicatedStorage.Vendor.FusionUtil.useContentSize)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)
local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local scope = Fusion.scoped(Fusion)

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "Settings"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)
scope:Hydrate(ui.Pages.Settings) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.34, 0.59), use(controlValue))
	end),
}

scope:Hydrate(ui.Pages.Settings.CloseButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

do -- settings portion
	local opts = {
		{
			Name = "Volume",
			Type = "Slider",
			Icon = "rbxassetid://0",
			defaultValue = 0.5,
			update = function(val)
				local master = SoundService:FindFirstChild("Master")
				if master then master.Volume = val end
			end,
		},
		{
			Name = "Music",
			Type = "Toggle",
			Icon = "rbxassetid://0",
			defaultValue = true,
			update = function(val)
				local music = SoundService.Master:FindFirstChild("Music")
				if music then
					if val then
						music.Volume = 1
					else
						music.Volume = 0
					end
				end
			end,
		},
		{
			Name = "SFX",
			Type = "Toggle",
			Icon = "rbxassetid://0",
			defaultValue = true,
			update = function(val)
				local music = SoundService.Master:FindFirstChild("SFX")
				if music then
					if val then
						music.Volume = 1
					else
						music.Volume = 0
					end
				end
			end,
		},
	}

	local values = {}
	for _, v in opts do
		values[v.Name] = scope:Value(v.defaultValue)
	end

	local function Slider(scope, val, opt)
		local sliderFrame = ReplicatedStorage.Assets.UI.Settings.Slider:Clone()
		table.insert(scope, sliderFrame)

		sliderFrame.TextLabel.Text = opt.Name
		sliderFrame.Icon.Image = opt.Icon

		local draggerJan = Janitor.new()

		scope:Hydrate(sliderFrame.Options.Slider) {
			[Fusion.OnEvent("MouseButton1Down")] = function()
				draggerJan:Add(
					UserInputService.InputEnded:Connect(function()
						draggerJan:Cleanup()
					end),
					"Disconnect"
				)
				draggerJan:Add(
					RunService.RenderStepped:Connect(function()
						local mousePos = UserInputService:GetMouseLocation()
						local clamped = math.clamp(
							mousePos.X,
							sliderFrame.Options.Slider.AbsolutePosition.X,
							sliderFrame.Options.Slider.AbsolutePosition.X
								+ sliderFrame.Options.Slider.AbsoluteSize.X
						)
						local percent = (
							clamped
							- sliderFrame.Options.Slider.AbsolutePosition.X
						) / sliderFrame.Options.Slider.AbsoluteSize.X

						val:set(percent)
					end),
					"Disconnect"
				)
			end,
		}

		scope:Hydrate(sliderFrame.Options.Slider.ToggleClicker) {
			Position = scope:Computed(function(use)
				return UDim2.fromScale(use(val), 0.5)
			end),
		}
		scope:Hydrate(sliderFrame.Options.Slider.Toggle) {
			Size = scope:Computed(function(use)
				return UDim2.fromScale(use(val), 1)
			end),
		}
		scope:Hydrate(sliderFrame.Options.TextFrame.Text) {
			Text = scope:Computed(function(use)
				return `{math.round(use(val) * 100)}%`
			end),
		}

		return sliderFrame
	end

	local function Toggle(scope, val, opt)
		local toggleFrame = ReplicatedStorage.Assets.UI.Settings.Toggle:Clone()
		table.insert(scope, toggleFrame)

		toggleFrame.TextLabel.Text = opt.Name
		toggleFrame.Icon.Image = opt.Icon

		scope:Hydrate(toggleFrame.Options.Toggle) {
			[Fusion.OnEvent("Activated")] = function()
				val:set(not Fusion.peek(val))
			end,
		}

		scope:Hydrate(toggleFrame.Options.Toggle.ToggleClicker) {
			Position = scope:Spring(
				scope:Computed(function(use)
					return if use(val)
						then UDim2.fromScale(0.735, 0.5)
						else UDim2.fromScale(0.264, 0.5)
				end),
				15,
				1
			),
		}
		scope:Hydrate(toggleFrame.Options.Toggle.Text) {
			Position = scope:Spring(
				scope:Computed(function(use)
					return if use(val)
						then UDim2.fromScale(0.22, 0.5)
						else UDim2.fromScale(0.671, 0.5)
				end),
				15,
				1
			),
			Text = scope:Computed(function(use): UDim2
				return if use(val) then "On" else "Off"
			end),
		}

		return toggleFrame
	end

	scope:Hydrate(ui.Pages.Settings.Scroll) {
		CanvasSize = useContentSize(
			scope,
			ui.Pages.Settings.Scroll.UIListLayout
		),
		[Fusion.Children] = scope:ForValues(opts, function(use, scope, value)
			local val = values[value.Name]

			if value.Type == "Slider" then
				return Slider(scope, val, value)
			elseif value.Type == "Toggle" then
				return Toggle(scope, val, value)
			end

			return nil
		end),
	}
end

scope:Hydrate(ui.Pages.Settings.CodesBox.RedeemButton) {
	[Fusion.OnEvent("Activated")] = function()
		local TryClaimCodeRF = Net:RemoteFunction("TryClaimCode")

		local result = TryClaimCodeRF:InvokeServer(
			ui.Pages.Settings.CodesBox.SearchBar.Type.Text
		)

		NotifyPlayer { Message = result }
	end,
}
