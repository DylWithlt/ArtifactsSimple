local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Buffs = require(ReplicatedStorage.Shared.Buffs)
local FormatDHMS = require(ReplicatedStorage.Shared.Modules.FormatDHMS)
local FormatDHMSColon =
	require(ReplicatedStorage.Shared.Modules.FormatDHMSColon)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local RewardIcons = require(ReplicatedStorage.Shared.RewardIcons)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)
local getValues = require(ReplicatedStorage.Vendor.TableUtil.getValues)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local status = ui.HUD.Status

local scope = Fusion.scoped(Fusion)

scope:Hydrate(status) {
	[Fusion.Children] = scope:ForValues(
		getValues(Buffs.Data),
		function(use, scope, value)
			local frame = status.Template:Clone()
			table.insert(scope, frame)
			frame.Visible = true
			frame.LayoutOrder = -2

			frame.Icon.Image = value.ImageID

			scope:Hydrate(frame.Title) {
				Text = scope:Computed(function(use, scope)
					local attribute = useAttribute(scope, player, value.Name)
					if not use(attribute) then return "" end

					return FormatDHMSColon(use(attribute))
				end),
			}

			local isHover = scope:Value(false)
			scope:Hydrate(frame) {
				Visible = useAttribute(scope, player, value.Name),
				[Fusion.OnEvent("MouseEnter")] = function()
					isHover:set(true)
				end,
				[Fusion.OnEvent("MouseLeave")] = function()
					isHover:set(false)
				end,
			}

			scope:Hydrate(frame.Hover) {
				Visible = isHover,
			}

			frame.Hover.WeatherName.Text = value.DisplayName
			frame.Hover.WeatherDescription.Text = value.Description

			return frame
		end
	),
}
