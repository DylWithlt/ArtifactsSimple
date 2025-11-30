local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local IsKeybind =
	require(StarterPlayer.StarterPlayerScripts.Client.Keybinds.IsKeybind)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local RewardIcons = require(ReplicatedStorage.Shared.RewardIcons)
local debounce = require(ReplicatedStorage.Vendor.FnUtil.debounce)
local filter = require(ReplicatedStorage.Vendor.TableUtil.filter)
local getValues = require(ReplicatedStorage.Vendor.TableUtil.getValues)
local useBoolToBinary =
	require(ReplicatedStorage.Vendor.FusionUtil.useBoolToBinary)
local useIsNonZero = require(ReplicatedStorage.Vendor.FusionUtil.useIsNonZero)

local scope = Fusion.scoped(Fusion)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")
local CodexFrame = ui.Pages.Codex
local MainFrame = CodexFrame.Main
local MainScroll = MainFrame.LeftSide.Bottom.Scroll

UnlockedTemplate = MainScroll:WaitForChild("UnlockedTemplate") :: ImageButton
LockedTemplate = MainScroll:WaitForChild("LockedTemplate") :: ImageButton

--// Configurations
local SCALE_WHEN_SELECTED = 1.1 -- difference between selected and unselected regions

--//  Functions'
local sortTypes = { "Unlocked", "Rarity", "Name", "Value" }

local selectedEntry = scope:Value(nil)
local selectedRegion = scope:Value("All")
local searchQuery = scope:Value("")
local sortMethod = scope:Value(sortTypes[1])
local discoveredIndex = scope:Value {}

local filtered = scope:Computed(function(use)
	local _region = use(selectedRegion)
	local _searchQuery = use(searchQuery)
	local _sortMethod = use(sortMethod)
	local _discoveredIndex = use(discoveredIndex)

	local _filtered = filter(getValues(Artifacts.Data), function(v)
		if v.Chance <= 0 then return false end
		if
			searchQuery ~= ""
			and not v.Name:lower():match(_searchQuery:lower())
		then
			return false
		end

		if _region == "All" then return true end

		return v.Digsite == _region
	end)

	table.sort(_filtered, function(a, b)
		if _sortMethod == "Rarity" then
			if a.Rarity ~= b.Rarity then return a.Chance > b.Chance end
		elseif _sortMethod == "Value" then
			if a.BaseValue ~= b.BaseValue then
				return a.BaseValue > b.BaseValue
			end
		elseif _sortMethod == "Unlocked" then
			if
				(_discoveredIndex[a.Name] ~= nil)
				~= (_discoveredIndex[b.Name] ~= nil)
			then
				return _discoveredIndex[a.Name] ~= nil
			end
		elseif _sortMethod == "Name" then
			if a.Name ~= b.Name then return a.Name < b.Name end
		end

		if a.Rarity ~= b.Rarity then return a.Chance < b.Chance end
		return a.Name < b.Name
	end)

	return _filtered
end)

local discovered = scope:Computed(function(use)
	local _discoveredIndex = use(discoveredIndex)

	return filter(use(filtered), function(v)
		return _discoveredIndex[v.Name]
	end)
end)

local contentSize = scope:Value(MainScroll.UIListLayout.AbsoluteContentSize)
scope:Hydrate(MainScroll.UIListLayout) {
	[Fusion.Out("AbsoluteContentSize")] = contentSize,
}

scope:Hydrate(MainScroll) {
	CanvasSize = scope:Computed(function(use)
		return UDim2.fromOffset(0, use(contentSize).Y + 6)
	end),

	[Fusion.Children] = scope:ForPairs(filtered, function(use, scope, i, entry)
		local _discoveredIndex = use(discoveredIndex)
		if not _discoveredIndex[entry.Name] then
			local frame = LockedTemplate:Clone()
			table.insert(scope, frame)
			frame.Visible = true
			frame.LayoutOrder = i
			frame.ItemImage.Image = entry.ImageID

			local rarityData = Artifacts.Rarities[entry.Rarity]
			frame.UIStroke.UIGradient.Color = rarityData.Gradient
			frame.Sunburst.ImageColor3 = rarityData.Color

			scope:Hydrate(frame) {
				[Fusion.OnEvent("Activated")] = function()
					selectedEntry:set {
						Name = "???",
						Undiscovered = true,
						ImageID = entry.ImageID,
					}
				end,
			}

			return i, frame
		end

		local frame = UnlockedTemplate:Clone()
		table.insert(scope, frame)
		frame.Visible = true
		frame.LayoutOrder = i

		scope:Hydrate(frame.UnlockFrame) {
			Visible = not _discoveredIndex[entry.Name].claimed,
			[Fusion.OnEvent("Activated")] = debounce(function()
				if _discoveredIndex[entry.Name].claimed then return end
				PlaySFX("Purchase")
				-- local ClaimCodexRewardRE = Net:RemoteEvent("ClaimCodexReward")
				-- ClaimCodexRewardRE:FireServer(entry.Name)
				task.wait(2)
			end),
		}
		if not _discoveredIndex[entry.Name].claimed then
			local reward = entry.CodexReward
			if reward then
				local rewardData = reward[1]

				local function getRewardIcon()
					if rewardData.Type == "Gold" then
						return RewardIcons.Gold
					elseif rewardData.Type == "Crate" then
						return RewardIcons.Crates
					elseif rewardData.Type == "Potion" then
						return RewardIcons.Potions
					elseif
						rewardData.Type == "Decoration"
						or rewardData.Type == "Artifact"
						or rewardData.Type == "Display"
					then
						return RewardIcons.Item
					end
				end

				local function getRewardText()
					if rewardData.Type == "Gold" then
						return `{FormatNumber(rewardData.Amount)}`
					elseif rewardData.Type == "Crate" then
						return `x{rewardData.Amount or 1} Tier {rewardData.Tier} {rewardData.Name}`
					elseif rewardData.Type == "Potion" then
						return `x{rewardData.Amount or 1} {(rewardData.Duration or 15 * 60) // 60}m {rewardData.Name}`
					elseif
						rewardData.Type == "Decoration"
						or rewardData.Type == "Artifact"
						or rewardData.Type == "Display"
					then
						return `x{rewardData.Amount or 1} {rewardData.Name}`
					end
				end

				local rewardIcon = getRewardIcon()
				local rewardText = getRewardText()

				scope:Hydrate(frame.UnlockFrame.RewardFrame.Icon) {
					Image = rewardIcon,
				}
				scope:Hydrate(frame.UnlockFrame.RewardFrame.Text) {
					Text = rewardText,
				}
			end
		end

		local rarityGradient = Artifacts.Rarities[entry.Rarity].Gradient

		local isHover = scope:Value(false)
		local isHighlighted = scope:Computed(function(use)
			return use(isHover)
				or use(selectedEntry)
					and use(entry.Name) == use(selectedEntry).Name
		end)

		scope:Hydrate(frame) {
			[Fusion.OnEvent("Activated")] = function()
				if
					use(selectedEntry)
					and use(selectedEntry).Name == entry.Name
				then
					selectedEntry:set(nil)
					return
				end
				selectedEntry:set(entry)
			end,
			[Fusion.OnEvent("MouseEnter")] = function()
				isHover:set(true)
			end,
			[Fusion.OnEvent("MouseLeave")] = function()
				isHover:set(false)
			end,
		}

		scope:Hydrate(frame.HoverBottomLeft) {
			Visible = isHighlighted,
		}
		scope:Hydrate(frame.HoverBottomLeft.UIGradient) {
			Color = rarityGradient,
		}
		scope:Hydrate(frame.HoverBottomRight) {
			Visible = isHighlighted,
		}
		scope:Hydrate(frame.HoverBottomRight.UIGradient) {
			Color = rarityGradient,
		}
		scope:Hydrate(frame.HoverTopLeft) {
			Visible = isHighlighted,
		}
		scope:Hydrate(frame.HoverTopLeft.UIGradient) {
			Color = rarityGradient,
		}
		scope:Hydrate(frame.HoverTopRight) {
			Visible = isHighlighted,
		}
		scope:Hydrate(frame.HoverTopRight.UIGradient) {
			Color = rarityGradient,
		}
		scope:Hydrate(frame.HoverShadow) {
			Visible = isHighlighted,
		}
		scope:Hydrate(frame.HoverShadow.UIGradient) {
			Color = rarityGradient,
		}
		scope:Hydrate(frame.UIStroke.HoverGradient) {
			Enabled = isHighlighted,
			Color = rarityGradient,
		}
		scope:Hydrate(frame.UIStroke.OffGradient) {
			Enabled = scope:Computed(function(use)
				return not use(isHighlighted)
			end),
			Color = rarityGradient,
		}

		if typeof(entry) ~= "table" then print("no name", entry) end
		scope:Hydrate(frame.ItemName) {
			Text = entry.Name,
		}
		scope:Hydrate(frame.Icon) {
			Image = entry.ImageID,
		}

		return i, frame
	end),
}

scope:Hydrate(MainFrame.LeftSide.Top.FilterButton.TextLabel) {
	Text = sortMethod,
}

scope:Hydrate(MainFrame.LeftSide.Top.SearchBar.Type) {
	[Fusion.Out("Text")] = searchQuery,
	-- [Fusion.OnEvent("FocusLost")] = function()
	-- searchQuery:set(MainFrame.LeftSide.Top.SearchBar.Type.Text)
	-- end,
}

local FilterList = CodexFrame.Main.LeftSide.Top.FilterButton.FilterByList
FilterList.Visible = false

scope:Hydrate(CodexFrame.Main.LeftSide.Top.FilterButton) {
	[Fusion.OnEvent("Activated")] = function()
		FilterList.Visible = not FilterList.Visible
	end,
}

scope:Hydrate(FilterList) {
	[Fusion.Children] = scope:ForValues(sortTypes, function(use, scope, value)
		if use(sortMethod) == value then return end

		return scope:New("ImageButton") {
			Image = "",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 27),
			[Fusion.OnEvent("Activated")] = function()
				sortMethod:set(value)
				FilterList.Visible = false
			end,
			[Fusion.Children] = {
				scope:New("TextLabel") {
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					Text = value,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0.07, 0.5),
					Size = UDim2.fromScale(0.8, 0.5),
					TextScaled = true,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontFace = Font.new(
						"rbxasset://fonts/families/Montserrat.json",
						Enum.FontWeight.ExtraBold
					),
				},
			},
		}
	end),
}

scope:Hydrate(MainFrame.LeftSide.Bottom.Bottom.ArtifactsAmount) {
	Text = scope:Computed(function(use)
		return `Artifacts: {#use(discovered)}/{#use(filtered)}`
	end),
}

scope:Hydrate(MainFrame.LeftSide.Bottom.Bottom.PercentageCompleted) {
	Text = scope:Computed(function(use)
		return `{math.floor((#use(discovered) / #use(filtered)) * 100)}% Completed`
	end),
}

-- INFO DISPLAY FRAME
scope:Hydrate(MainFrame.InfoDisplay.Top.ItemName) {
	Text = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.Name) then return "Select an Item!" end

		return data.Name
	end),
}
scope:Hydrate(MainFrame.InfoDisplay.ItemDescription) {
	Text = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.Rarity) then return "???" end

		return data.Description
	end),
}
scope:Hydrate(MainFrame.InfoDisplay.Basket.Title) {
	TextColor3 = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.Rarity) then
			return Color3.fromRGB(255, 255, 255)
		end

		return Artifacts.Rarities[data.Rarity].Color
	end),
	Text = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.Rarity) then return "???" end

		return data.Rarity
	end),
}
scope:Hydrate(MainFrame.InfoDisplay.Basket.Icon) {
	Image = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.ImageID) then
			return "rbxassetid://92907206427318"
		end

		return data.ImageID
	end),
	ImageColor3 = scope:Computed(function(use)
		local data = use(selectedEntry)
		if data and data.Undiscovered then return Color3.fromRGB(27, 27, 27) end

		return Color3.fromRGB(255, 255, 255)
	end),
}
scope:Hydrate(MainFrame.InfoDisplay.RegionBox.Keybind) {
	Text = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.Digsite) then return "???" end

		return data.Digsite
	end),
}
scope:Hydrate(MainFrame.InfoDisplay.SellValue.Keybind) {
	Text = scope:Computed(function(use)
		local data = use(selectedEntry)
		if not (data and data.BaseValue) then return "? Gold" end

		return `{data.BaseValue} Gold`
	end),
}

local pageEnabled = scope:Computed(function(use)
	return use(ActivePageValue) == "Codex"
end)
local controlValue = scope:Spring(useBoolToBinary(scope, pageEnabled), 25, 1)
scope:Hydrate(CodexFrame) {
	Visible = useIsNonZero(scope, controlValue),
	Size = scope:Computed(function(use)
		return UDim2.fromScale(0.25, 0.25)
			:Lerp(UDim2.fromScale(0.5, 0.55), use(controlValue))
	end),
}

scope:Hydrate(ui.HUD.PageButtons.CodexButton) {
	[Fusion.OnEvent("Activated")] = function()
		PlaySFX("UI click")
		ActivePageValue:set(Fusion.peek(ActivePageValue) ~= "Codex" and "Codex")
	end,
}

scope:Hydrate(CodexFrame.CloseButton) {
	[Fusion.OnEvent("Activated")] = function()
		ActivePageValue:set(nil)
	end,
}

local UpdateCodexRE = Net:RemoteEvent("UpdateCodex")
UpdateCodexRE.OnClientEvent:Connect(function(payload)
	discoveredIndex:set(payload)
end)
