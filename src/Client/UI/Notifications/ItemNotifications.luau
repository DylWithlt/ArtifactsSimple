local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local player = Players.LocalPlayer

local UI = player.PlayerGui:WaitForChild("UI")
local ItemObtained = UI.HUD.ItemObtained
local _ItemBox = ItemObtained.Items.ItemBox

-- state
local isActive = false
local expiresAt = 0
local DEFAULT_DURATION = 3 -- seconds to keep the panel visible (tweak as desired)

-- ensure the template is hidden and container starts hidden
ItemObtained.Visible = false
_ItemBox.Visible = false

-- helper: destroy all clones except the template
local function clearPopulatedBoxes()
	for _, child in ipairs(ItemObtained.Items:GetChildren()) do
		if child:IsA("Frame") and child ~= _ItemBox then child:Destroy() end
	end
end

type ItemNotificationMessage = {
	ItemName: string,
	Message: string,
	Duration: number,
	NewItem: boolean,
}

local scope = Fusion.scoped(Fusion)

-- populate a cloned ItemBox from itemData (attempts common child names)
local function populateBox(box, itemData)
	itemData = itemData or {}

	local rarityData = Artifacts.Rarities[itemData.Rarity]

	box.Inner.Icon.Image = itemData.ImageID
	box.Inner.Sunburst.ImageColor3 = rarityData.Color
	box.Inner.UIStroke.UIGradient.Color = rarityData.Gradient
end

-- optional duration overrides default hide time for this call
local function DisplayItem(itemNotif: ItemNotificationMessage)
	local duration = itemNotif.Duration or DEFAULT_DURATION
	local artifactName = itemNotif.ItemName

	local artifactInfo = Artifacts.Data[artifactName]
	if not artifactInfo then
		warn("no data for", artifactName)
		return
	end

	-- clone & populate
	local boxClone = _ItemBox:Clone()
	boxClone.Name = artifactName
	boxClone.Visible = true
	populateBox(boxClone, artifactInfo)
	boxClone.Parent = ItemObtained.Items

	local sizeTarget = scope:Value(UDim2.fromScale(0.2, 0.2))
	scope:Hydrate(boxClone.Inner) {
		Size = scope:Spring(sizeTarget, 20, 0.5),
	}
	task.delay(0.01, function()
		sizeTarget:set(UDim2.fromScale(1, 1))
	end)

	-- show container if not visible
	if not isActive then
		isActive = true
		ItemObtained.Size = UDim2.fromScale(0.05, 0.05)
		ItemObtained.Visible = true

		-- PLACEHOLDER: tween/animate ItemObtained in here later
		-- e.g. spawn(function() TweenService:Create(ItemObtained, ...):Play() end)
		TweenService:Create(
			ItemObtained,
			TweenInfo.new(0.25),
			{ Size = UDim2.fromScale(0.3, 0.1) }
		):Play()
	end

	ItemObtained.Message.Text = itemNotif.Message
	ItemObtained.Codex.Visible = itemNotif.NewItem

	-- reset/extend hide timer to `duration` seconds from now (this behavior restarts the hide timer each call)
	expiresAt = tick() + duration

	return boxClone
end

-- update loop: check timer and hide when expired
RunService.Heartbeat:Connect(function()
	if isActive and tick() >= expiresAt then
		isActive = false

		-- PLACEHOLDER: tween/animate ItemObtained out here before hiding
		-- e.g.
		task.spawn(function()
			TweenService:Create(
				ItemObtained,
				TweenInfo.new(0.25),
				{ Size = UDim2.fromScale(0.05, 0.05) }
			):Play()
			task.wait(0.25)
			ItemObtained.Visible = false
		end)

		-- for now just toggle visibility off and clear clones
		ItemObtained.Visible = false

		clearPopulatedBoxes()
	end
end)

return DisplayItem
