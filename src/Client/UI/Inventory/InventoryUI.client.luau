local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local FormatNumber = require(ReplicatedStorage.Shared.Modules.FormatNumber)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LocalShovelTracker = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Inventory.LocalShovelTracker
)
local Net = require(ReplicatedStorage.Packages.Net)
local Passes = require(ReplicatedStorage.Shared.Passes)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local Potions = require(ReplicatedStorage.Shared.Potions)
local filter = require(ReplicatedStorage.Vendor.TableUtil.filter)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)
local useInvert = require(ReplicatedStorage.Vendor.FusionUtil.useInvert)
local useProperty = require(ReplicatedStorage.Vendor.FusionUtil.useProperty)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")
local hotbarUI = ui.HUD.Hotbar

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local scope = Fusion.scoped(Fusion)

local idxToEnum = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
	Enum.KeyCode.Zero,
}

local numHotbarSlots = 8
local _hotbar = {}
for i = 1, numHotbarSlots do
	table.insert(_hotbar, { index = i, tool = scope:Value(nil) })
end

local function getHeldTool()
	local char = player.Character
	if not char then return end

	return char:FindFirstChildWhichIsA("Tool")
end

local hotbar = _hotbar
local tools = scope:Value(player.Backpack:GetChildren())
local heldTool = scope:Value(nil)

local trackedToolsCache = {}
local function cleanupTools()
	-- Clear all tool references
	tools:set {}
	heldTool:set(nil)

	-- Clear hotbar slots
	for _, slot in ipairs(hotbar) do
		slot.tool:set(nil)
	end

	-- Clear tracked tools cache
	trackedToolsCache = {}
end

scope:Observer(heldTool):onBind(function()
	print("held tool", Fusion.peek(heldTool))
end)

local function getEmptyHotbarSlot()
	for k, v in hotbar do
		if Fusion.peek(v.tool) == nil then return k end
	end
	return nil
end

local function allocateNewItem(tool)
	local emptySlot = getEmptyHotbarSlot()
	if not emptySlot then return end

	hotbar[emptySlot].tool:set(tool)
end

local function toolInToolbar(tool)
	for k, v in hotbar do
		if Fusion.peek(v.tool) == tool then return k end
	end
	return nil
end

local function updTools()
	local _heldTool = getHeldTool()
	heldTool:set(_heldTool)

	print("updating tools")

	-- Clean up any destroyed tools from hotbar FIRST
	for _, slot in ipairs(hotbar) do
		local _tool = Fusion.peek(slot.tool)
		if
			_tool
			and (
				not _tool.Parent
				or (
					_tool.Parent ~= player.Backpack
					and (player.Character and _tool.Parent ~= player.Character)
				)
			)
		then
			slot.tool:set(nil)
		end
	end

	-- Gather current tools (include held tool even if in hand)
	local backpack = player.Backpack:GetChildren()
	if _heldTool then table.insert(backpack, _heldTool) end

	local toolList = filter(backpack, function(value)
		return value:IsA("Tool") and not value:HasTag("DiggingTool")
	end)

	-- Filter out any destroyed tools
	toolList = filter(toolList, function(tool)
		return tool.Parent ~= nil
	end)

	-- Create a set of current valid tools for quick lookup
	local currentToolsSet = {}
	for _, tool in ipairs(toolList) do
		currentToolsSet[tool] = true
	end

	-- Remove tools from hotbar that are no longer in backpack/character
	for _, slot in ipairs(hotbar) do
		local slotTool = Fusion.peek(slot.tool)
		if slotTool and not currentToolsSet[slotTool] then
			slot.tool:set(nil)
		end
	end

	-- preserve previous order where possible
	local oldList = Fusion.peek(tools) or {}
	local present = {}
	for _, t in ipairs(toolList) do
		present[t] = true
	end

	local newOrdered = {}

	-- Keep old tools (in same order) if still present and valid
	for _, t in ipairs(oldList) do
		if present[t] and t.Parent ~= nil then
			table.insert(newOrdered, t)
			present[t] = nil -- mark consumed so we don't duplicate
		end
	end

	-- Append any remaining (new) tools in the order we found them
	for _, t in ipairs(toolList) do
		if present[t] and t.Parent ~= nil then
			table.insert(newOrdered, t)
			present[t] = nil
		end
	end

	-- commit the preserved order
	tools:set(newOrdered)

	-- update trackedToolsCache: allocate for newly-seen, remove missing
	local presentNew = {}
	for _, v in ipairs(newOrdered) do
		if v.Parent ~= nil then -- Only track valid tools
			presentNew[v] = true
			if not trackedToolsCache[v] and not v:HasTag("DiggingTool") then
				allocateNewItem(v)
			end
			trackedToolsCache[v] = true
		end
	end

	-- cleanup any entries that disappeared or are invalid
	for t, _ in pairs(trackedToolsCache) do
		if not presentNew[t] or t.Parent == nil then
			trackedToolsCache[t] = nil
		end
	end
end

local function trackBackpack()
	local backpack = player:FindFirstChild("Backpack")
	backpack.ChildAdded:Connect(updTools)
	backpack.ChildRemoved:Connect(updTools)
	updTools()
end

local function trackCharacter(character)
	character.ChildRemoved:Connect(updTools)
	updTools()
end

player.ChildAdded:Connect(trackBackpack)
trackBackpack()
player.CharacterAdded:Connect(trackCharacter)
if player.Character then trackCharacter(player.Character) end

player.CharacterRemoving:Connect(function()
	cleanupTools()
end)

local function toggleToolEquip(tool)
	-- Don't attempt to equip destroyed or missing tools
	if not tool or tool.Parent == nil then
		local slotIndex = toolInToolbar(tool)
		if slotIndex then hotbar[slotIndex].tool:set(nil) end
		return
	end

	local equipped = Fusion.peek(heldTool)
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid then return end

	humanoid:UnequipTools()
	if tool.Parent == nil then return end
	if equipped ~= tool then
		humanoid:EquipTool(tool)
		heldTool:set(tool)
	end
end

do -- shovel
	local shovel = LocalShovelTracker

	scope:Hydrate(hotbarUI.Toolbar.ShovelSpot) {
		[Fusion.OnEvent("Activated")] = function()
			local _shovel = Fusion.peek(shovel)
			if _shovel then toggleToolEquip(_shovel) end
		end,
		Size = scope:Spring(
			scope:Computed(function(use)
				return if use(shovel) == use(heldTool)
					then UDim2.fromScale(1.1, 1.1)
					else UDim2.fromScale(1, 1)
			end),
			25,
			1
		),
	}

	scope:Hydrate(hotbarUI.Toolbar.ShovelSpot.ItemName) {
		Text = scope:Computed(function(use)
			local _shovel = use(shovel)
			if not _shovel then return "" end

			return _shovel:GetAttribute("DisplayName")
		end),
	}

	UserInputService.InputBegan:Connect(function(inp, gpe)
		if gpe then return end
		if inp.KeyCode == Enum.KeyCode.One then
			local _shovel = Fusion.peek(shovel)
			if _shovel then toggleToolEquip(_shovel) end
		end
	end)
end

local isDragging = false
local mouseDownLoc = nil
local draggingTool = nil
local draggingPreview = nil

local selected = scope:Value {}
local selectionMode = scope:Value(nil)
local hoveredItem = scope:Value(nil)

do -- tool tip
	local tooltip = ui.HUD.TooltipSmall
	scope:Hydrate(tooltip) {
		Visible = scope:Computed(function(use, scope)
			return use(hoveredItem) ~= nil
				and use(useProperty(scope, use(hoveredItem), "Parent"))
					~= nil
		end),
	}
	scope:Hydrate(tooltip.RarityText) {
		RichText = true,
		Text = scope:Computed(function(use)
			local item = use(hoveredItem)
			if not item then return "" end
			if item:GetAttribute("Type") == "Consumable" then
				return item:GetAttribute("Name") or "Potion"
			end
			if item:GetAttribute("Type") ~= "Artifact" then return "" end

			local text = Artifacts:getArtifactString {
				Name = item:GetAttribute("Name") or item.Name,
				-- Condition = Artifacts:GetConditionFromValue(
				-- 	item:GetAttribute("ConditionValue")
				-- ),
				Size = item:GetAttribute("Size"),
				Modifier = item:GetAttribute("Modifier"),
			}

			return text
		end),
	}
	scope:Hydrate(tooltip.ConditionText) {
		Text = scope:Computed(function(use)
			local item = use(hoveredItem)
			if not item then return "" end
			if item:GetAttribute("Type") ~= "Artifact" then return "" end

			local conditionInfo = Artifacts:GetConditionFromValue(
				item:GetAttribute("ConditionValue")
			)
			local conditionName = "Common"
			if conditionInfo then conditionName = conditionInfo.Name end

			return `[{conditionName}]\n{item:GetAttribute("ConditionValue") or ""}`
		end),
		TextColor3 = scope:Computed(function(use)
			local item = use(hoveredItem)
			if not item then return Color3.fromRGB(255, 255, 255) end
			if item:GetAttribute("Type") ~= "Artifact" then
				return Color3.fromRGB(255, 255, 255)
			end

			local conditionInfo = Artifacts:GetConditionFromValue(
				item:GetAttribute("ConditionValue")
			)
			local conditionName = "Common"
			if conditionInfo then conditionName = conditionInfo.Name end

			local conditionColor =
				Artifacts:GetColorFromCondition(conditionName)

			return conditionColor or Color3.fromRGB(255, 255, 255)
		end),
	}
	scope:Hydrate(tooltip.GoldText) {
		Text = scope:Computed(function(use)
			local item = use(hoveredItem)
			if not item then return "" end

			local value = item:GetAttribute("Value")
			return `{value and FormatNumber(value) or "~"} Gold`
		end),
	}
	scope:Hydrate(tooltip.GoldSecText) {
		Text = scope:Computed(function(use)
			local item = use(hoveredItem)
			if not item then return "" end

			local value = math.floor((item:GetAttribute("Value") or 1) * 0.1)
			return `{value and FormatNumber(value) or "~"} Gold/s`
		end),
	}

	RunService.RenderStepped:Connect(function()
		local item = Fusion.peek(hoveredItem)
		if not item then
			tooltip.Visible = false
			return
		end

		local mousePos = UserInputService:GetMouseLocation()
		local corner = GuiService:GetGuiInset()
		tooltip.Position = UDim2.fromOffset(mousePos.X, mousePos.Y - corner.Y)
	end)
end

local function toggleFavoriteItem(tool)
	local newVal = not tool:GetAttribute("Favorited")
	tool:SetAttribute("Favorited", newVal)

	local FavoriteToolRE: RemoteEvent = Net:RemoteEvent("FavoriteTool")
	FavoriteToolRE:FireServer(tool, newVal)

	if newVal then
		local _selected = Fusion.peek(selected)
		_selected[tool] = nil
		selected:set(_selected)
	end
end

local function createItemFrame(scope, tool)
	if not tool or tool.Parent == nil then
		return Instance.new("Frame") -- Return empty frame as fallback
	end

	local frame = hotbarUI.Templates.ItemTemplate:Clone()
	frame.Visible = true

	local name = "Tool"
	local image = "rbxassetid://0"
	local rarity = "Common"
	local gradient = nil

	local toolType = tool:GetAttribute("Type")
	if toolType == "Artifact" then
		local data = Artifacts.Data[tool:GetAttribute("Name")]

		name = Artifacts:getArtifactString {
			Name = tool:GetAttribute("Name") or tool.Name,
			Condition = Artifacts:GetConditionFromValue(
				tool:GetAttribute("ConditionValue")
			).Name,
			Size = tool:GetAttribute("Size"),
			Modifier = tool:GetAttribute("Modifier"),
		}
		image = data.ImageID
		rarity = data.Rarity
		gradient = Artifacts.Rarities[rarity].Gradient
	elseif toolType == "Consumable" then
		local data = Potions.Lut[tool:GetAttribute("Name")]
		name = data.DisplayName or data.Name or tool.Name
		image = data.ImageID
	end

	local isFavorited = useAttribute(scope, tool, "Favorited")

	scope:Hydrate(frame.Favorite) {
		Visible = isFavorited,
	}

	scope:Hydrate(frame) {
		[Fusion.OnEvent("Activated")] = function()
			local selectionMode = Fusion.peek(selectionMode)
			if selectionMode == "Delete" then
				if tool:GetAttribute("Favorited") then return end

				local _selected = Fusion.peek(selected)
				_selected[tool] = if _selected[tool] then nil else true
				selected:set(_selected)
				return
			elseif selectionMode == "Favorite" then
				toggleFavoriteItem(tool)
				PlaySFX("UI click")
				return
			end

			PlaySFX("UI click")
			toggleToolEquip(tool)
		end,
		[Fusion.OnEvent("MouseButton1Down")] = function()
			mouseDownLoc = UserInputService:GetMouseLocation()
			draggingTool = tool
		end,
		[Fusion.OnEvent("MouseButton2Down")] = function()
			toggleFavoriteItem(tool)
		end,
		[Fusion.OnEvent("MouseEnter")] = function()
			hoveredItem:set(tool)
			PlaySFX("HoverUI")
		end,
		[Fusion.OnEvent("MouseLeave")] = function()
			hoveredItem:set(nil)
		end,
	}

	local isSelectedColor = scope:Spring(
		scope:Computed(function(use)
			return if use(selected)[tool]
				then Color3.fromRGB(127, 0, 7)
				else Color3.fromRGB(255, 255, 255)
		end),
		35,
		1
	)
	scope:Hydrate(frame.Icon) {
		ImageColor3 = isSelectedColor,
	}
	scope:Hydrate(frame.ItemName) {
		TextColor3 = isSelectedColor,
	}

	frame.Icon.Image = image
	frame.ItemName.Text = name
	if gradient then frame.UIStroke.OffGradient.Color = gradient end

	local isHover = scope:Value(false)

	local shouldHighlight = scope:Computed(function(use)
		return use(heldTool) == tool or use(isHover)
	end)
	scope:Hydrate(frame.HoverBottomLeft) { Visible = shouldHighlight }
	scope:Hydrate(frame.HoverBottomRight) {
		Visible = shouldHighlight,
	}
	scope:Hydrate(frame.HoverTopLeft) { Visible = shouldHighlight }
	scope:Hydrate(frame.HoverTopRight) { Visible = shouldHighlight }
	scope:Hydrate(frame.UIStroke.HoverGradient) {
		Enabled = shouldHighlight,
	}
	scope:Hydrate(frame.UIStroke.OffGradient) {
		Enabled = scope:Computed(function(use)
			return not use(shouldHighlight)
		end),
	}

	return frame
end

local function getHoveredSlot()
	local mousePos = UserInputService:GetMouseLocation()
	local outer = GuiService:GetGuiInset()
	mousePos = mousePos - Vector2.yAxis * outer.Y

	for _, v in hotbar do
		if not v.frame then continue end

		local absPos = v.frame.AbsolutePosition
		local absSize = v.frame.AbsoluteSize

		if
			(mousePos.X >= absPos.X and mousePos.X <= absPos.X + absSize.X)
			and (mousePos.Y >= absPos.Y and mousePos.Y <= absPos.Y + absSize.Y)
		then
			return v
		end
	end

	return nil
end

RunService.RenderStepped:Connect(function()
	local mouseLoc = UserInputService:GetMouseLocation()
	local outer = GuiService:GetGuiInset()

	if not isDragging and mouseDownLoc then
		local dst = (mouseLoc - mouseDownLoc).Magnitude
		if dst > 20 then
			-- initiate drag
			isDragging = true
			print("dragging true")

			-- create dragging model

			local frame: ImageButton = createItemFrame(scope, draggingTool)
			frame.Interactable = false
			frame.Active = false
			frame.AutoButtonColor = false
			frame.Size = UDim2.fromOffset(75, 75)
			frame.Parent = ui.HUD
			draggingPreview = frame
		end
	end

	if not draggingPreview then return end
	draggingPreview.Position =
		UDim2.fromOffset(mouseLoc.X, mouseLoc.Y - outer.Y)
end)

UserInputService.InputEnded:Connect(function(inp, gpe)
	mouseDownLoc = nil

	if not isDragging then return end
	if draggingPreview then
		draggingPreview:Destroy()
		draggingPreview = nil
	end
	isDragging = false

	if draggingTool then
		local inHotbar = toolInToolbar(draggingTool)
		local hoveredSlot = getHoveredSlot()

		if inHotbar then
			hotbar[inHotbar].tool:set(
				hoveredSlot and Fusion.peek(hoveredSlot.tool) or nil
			)
		end
		if hoveredSlot then hoveredSlot.tool:set(draggingTool) end
	end

	draggingTool = nil
end)

do -- toolbar/hotbar
	scope:Hydrate(hotbarUI.Toolbar) {
		[Fusion.Children] = scope:ForPairs(
			hotbar,
			function(use, scope, key, value)
				local slotUI = hotbarUI.Toolbar.Template:Clone()
				slotUI.Visible = true
				slotUI.Name = value.index + 1
				table.insert(scope, slotUI)
				slotUI.Keybind.Text = value.index + 1
				slotUI.LayoutOrder = value.index + 1 -- offset for shovel slot

				scope:Hydrate(slotUI) {
					Size = scope:Spring(
						scope:Computed(function(use)
							return if use(heldTool)
									and use(value.tool) == use(heldTool)
								then UDim2.fromScale(1.1, 1.1)
								else UDim2.fromScale(1, 1)
						end),
						25,
						1
					),
					[Fusion.Children] = scope:Computed(function(use, scope)
						local tool = use(value.tool)
						if not tool then return nil end

						local _frame = createItemFrame(scope, tool)
						table.insert(scope, _frame)
						return _frame
					end),
				}

				value.frame = slotUI

				return key, slotUI
			end
		),
	}

	UserInputService.InputBegan:Connect(function(inp, gpe)
		if gpe then return end

		local idx = table.find(idxToEnum, inp.KeyCode)

		if idx then
			local toolbarEntry = hotbar[idx - 1]
			if toolbarEntry then
				local tool = Fusion.peek(toolbarEntry.tool)
				if tool then toggleToolEquip(tool) end
			end
		end
	end)
end

do -- inventory
	local isVisible = scope:Value(false)
	scope:Hydrate(hotbarUI.Inventory) {
		Visible = isVisible,
	}

	scope:Hydrate(hotbarUI.OpenInventoryButton.Text) {
		Text = scope:Computed(function(use)
			return if use(isVisible)
				then "Open Inventory (`)"
				else "Close Inventory (`)"
		end),
	}

	scope:Hydrate(hotbarUI.OpenInventoryButton.Text.KeyboardArrowUp) {
		Rotation = scope:Spring(
			scope:Computed(function(use)
				return if use(isVisible) then 180 else 0
			end),
			20,
			0.5
		),
	}

	local filterMode = scope:Value("All")
	local sortMode = scope:Value("Rarity")
	local searchTerm = scope:Value("")

	local nonHotbarItems = scope:Computed(function(use)
		local _filterMode = use(filterMode)
		local filtered = filter(use(tools), function(tool)
			for _, v in hotbar do
				if use(v.tool) == tool then return false end
			end
			if not tool.Name:lower():find(use(searchTerm):lower()) then
				return false
			end
			if _filterMode == "Artifacts" then
				if tool:GetAttribute("Type") ~= "Artifact" then return false end
			elseif _filterMode == "Consumables" then
				if tool:GetAttribute("Type") ~= "Consumable" then
					return false
				end
			end

			return true
		end)

		local _sortMode = use(sortMode)
		local _heldTool = use(heldTool)

		table.sort(filtered, function(a, b)
			if _sortMode == "Name" then
				local aName = a:GetAttribute("Name")
				local bName = b:GetAttribute("Name")
				if aName ~= bName then return aName < bName end
			elseif _sortMode == "Rarity" then
				local aRarity = a:GetAttribute("Rarity")
				local bRarity = b:GetAttribute("Rarity")
				if aRarity and bRarity then
					if aRarity ~= bRarity then
						return Artifacts.RarityOrderLUT[aRarity]
							< Artifacts.RarityOrderLUT[bRarity]
					end
				end
			elseif _sortMode == "Value" then
				local aValue = a:GetAttribute("Value")
				local bValue = b:GetAttribute("Value")
				if aValue and bValue then
					if aValue ~= bValue then return aValue > bValue end
				elseif aValue then
					return true
				else
					return false
				end
			end

			return a.Name < b.Name
		end)

		return filtered
	end)

	UserInputService.InputBegan:Connect(function(inp, gpe)
		if gpe then return end

		if inp.KeyCode == Enum.KeyCode.Backquote then
			isVisible:set(not Fusion.peek(isVisible))
		end
	end)

	local contentSize = scope:Value(Vector2.zero)

	scope:Hydrate(hotbarUI.Inventory.Main.ScrollFrame.UIGridLayout) {
		[Fusion.Out("AbsoluteContentSize")] = contentSize,
	}

	scope:Hydrate(hotbarUI.Inventory.Main.ScrollFrame) {
		CanvasSize = scope:Computed(function(use)
			return UDim2.fromOffset(0, use(contentSize).Y + 10)
		end),
		[Fusion.Children] = scope:ForPairs(
			nonHotbarItems,
			function(use, scope, key, tool)
				local frame =
					hotbarUI.Inventory.Main.ScrollFrame.Template:Clone()
				frame.Visible = true
				frame.LayoutOrder = key
				table.insert(scope, frame)

				local itemFrame = createItemFrame(scope, tool)
				itemFrame.Parent = frame

				return key, frame
			end
		),
	}

	scope:Hydrate(hotbarUI.Inventory.Tabs.SearchBar.Type) {
		[Fusion.Out("Text")] = searchTerm,
	}

	do -- sort method
		local listOpen = scope:Value()

		local filterTypes = { "Name", "Rarity", "Value" }

		scope:Hydrate(hotbarUI.Inventory.Tabs.FilterButton) {
			[Fusion.OnEvent("Activated")] = function()
				listOpen:set(not Fusion.peek(listOpen))
				PlaySFX("UI click")
			end,
		}
		scope:Hydrate(hotbarUI.Inventory.Tabs.FilterButton.Icon) {
			Rotation = scope:Spring(
				scope:Computed(function(use)
					return if use(listOpen) then 180 else 0
				end),
				20,
				0.5
			),
		}
		scope:Hydrate(hotbarUI.Inventory.Tabs.FilterButton.Chosen) {
			Text = sortMode,
		}
		scope:Hydrate(hotbarUI.Inventory.Tabs.FilterButton.FilterByList) {
			Visible = listOpen,
			[Fusion.Children] = scope:ForValues(
				filterTypes,
				function(use, scope, value)
					local frame =
						hotbarUI.Inventory.Tabs.FilterButton.FilterByList.Template:Clone()
					table.insert(scope, frame)
					frame.Visible = use(sortMode) ~= value
					frame.TextLabel.Text = value
					scope:Hydrate(frame) {
						[Fusion.OnEvent("Activated")] = function()
							sortMode:set(value)
							listOpen:set(false)
						end,
					}
					return frame
				end
			),
		}
	end

	do -- filters
		local categories = { "All", "Artifacts", "Consumables" }

		scope:Hydrate(hotbarUI.Inventory.Main.Left) {
			[Fusion.Children] = scope:ForPairs(
				categories,
				function(use, scope, key, value)
					local frame = hotbarUI.Inventory.Main.Left.Template:Clone()
					frame.Visible = true
					table.insert(scope, frame)
					frame.LayoutOrder = key
					frame.Keybind.Text = value

					scope:Hydrate(frame) {
						[Fusion.OnEvent("Activated")] = function()
							filterMode:set(value)
						end,
						Size = scope:Spring(
							scope:Computed(function(use)
								return if use(filterMode) == value
									then UDim2.fromScale(2.668, 0.175)
									else UDim2.fromScale(2, 0.13)
							end),
							20,
							0.5
						),
					}

					return key, frame
				end
			),
		}
	end

	do -- selection mode
		local selects = hotbarUI.Inventory.Main.Right

		scope:Hydrate(selects.DeleteButton) {
			[Fusion.OnEvent("Activated")] = function()
				if Fusion.peek(selectionMode) == "Delete" then
					selectionMode:set(nil)
					selected:set {}
					return
				end

				PlaySFX("UI click")

				selectionMode:set("Delete")
				selected:set {}
			end,
			Size = scope:Spring(
				scope:Computed(function(use)
					return if use(selectionMode) == "Delete"
						then UDim2.fromScale(1.2, 1.2)
						else UDim2.fromScale(1, 1)
				end),
				15,
				1
			),
			BackgroundColor3 = scope:Spring(
				scope:Computed(function(use)
					return if use(selectionMode) == "Delete"
						then Color3.fromRGB(148, 0, 2)
						else Color3.fromRGB(0, 0, 0)
				end),
				15,
				1
			),
		}
		scope:Hydrate(selects.DeleteButton.Confirm) {
			Visible = scope:Computed(function(use)
				return use(selectionMode) == "Delete"
			end),
			[Fusion.OnEvent("Activated")] = function()
				-- TODO: Send a list of items selected to the server for deletion.
				local _selected = Fusion.peek(selected)
				local selectedTools = getKeys(_selected)

				local RequestToolDeletionsRE: RemoteEvent =
					Net:RemoteEvent("RequestToolDeletions")
				RequestToolDeletionsRE:FireServer(selectedTools)

				PlaySFX("Delete Item")

				selectionMode:set(nil)
				selected:set {}
			end,
		}

		scope:Hydrate(selects.FavoriteButton) {
			[Fusion.OnEvent("Activated")] = function()
				if Fusion.peek(selectionMode) == "Favorite" then
					selectionMode:set(nil)
					return
				end

				selectionMode:set("Favorite")
			end,
			Size = scope:Spring(
				scope:Computed(function(use)
					return if use(selectionMode) == "Favorite"
						then UDim2.fromScale(1.2, 1.2)
						else UDim2.fromScale(1, 1)
				end),
				15,
				1
			),
			BackgroundColor3 = scope:Spring(
				scope:Computed(function(use)
					return if use(selectionMode) == "Favorite"
						then Color3.fromRGB(35, 180, 213)
						else Color3.fromRGB(0, 0, 0)
				end),
				15,
				1
			),
		}
	end

	do -- autosell
		local hasAutoSell = useAttribute(scope, player, "AutoSell")
		local autoSellRarities = scope:Value {}
		local autoSellMinThresh = scope:Value(0)

		scope:Hydrate(hotbarUI.Inventory.Main.AutoSell.Locked) {
			Visible = useInvert(scope, hasAutoSell),
			[Fusion.OnEvent("Activated")] = function()
				MarketplaceService:PromptGamePassPurchase(
					player,
					Passes.FromName.AutoSell.passId
				)
			end,
		}

		for _, v in
			hotbarUI.Inventory.Main.AutoSell.Inner.Rarities:GetChildren()
		do
			if not v:IsA("Frame") then continue end

			local id = v.Name
			scope:Hydrate(v.Options.Toggle) {
				Active = true,
				[Fusion.OnEvent("Activated")] = function()
					local UpdateAutoSellRaritySetting =
						Net:RemoteEvent("UpdateAutoSellRaritySetting")

					UpdateAutoSellRaritySetting:FireServer(
						id,
						not Fusion.peek(autoSellRarities)[id]
					)
				end,
			}
			scope:Hydrate(v.Options.Toggle.ToggleIcon) {
				Visible = scope:Computed(function(use)
					return use(autoSellRarities)[id] ~= nil
				end),
			}
		end

		scope:Hydrate(
			hotbarUI.Inventory.Main.AutoSell.Inner.ValueThreshold.Options.Toggle
		) {
			Text = autoSellMinThresh,
			[Fusion.OnEvent("FocusLost")] = function()
				local UpdateAutoSellThreshSettingRE =
					Net:RemoteEvent("UpdateAutoSellThreshSetting")

				local toNum = tonumber(
					hotbarUI.Inventory.Main.AutoSell.Inner.ValueThreshold.Options.Toggle.Text
				)
				if toNum and toNum > 0 then
					UpdateAutoSellThreshSettingRE:FireSever(toNum)
				else
					hotbarUI.Inventory.Main.AutoSell.Inner.ValueThreshold.Options.Toggle.Text =
						Fusion.peek(autoSellMinThresh)
				end
			end,
		}

		local AutoSellUpdateRE = Net:RemoteEvent("AutoSellUpdateRE")
		AutoSellUpdateRE.OnClientEvent:Connect(function(data)
			autoSellMinThresh:set(data.minValue)
			autoSellRarities:set(data.enabledRarities)
		end)
	end
end
