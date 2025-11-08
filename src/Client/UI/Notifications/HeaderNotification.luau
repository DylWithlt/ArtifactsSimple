-- Services
local HTTPService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local RunService = game:GetService("RunService")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)

local NotificationService = {}
NotificationService.__index = NotificationService

-- Modules
local player = Players.LocalPlayer

-- UI References
local ui = player.PlayerGui:WaitForChild("UI")
local HUDFrame = ui:WaitForChild("HUD") :: Frame
local NotificationBase = ReplicatedStorage.Assets.UI.Notifications.Notification

-- Constants
local MESSAGE_POSITION = UDim2.new(0.5, 0, 0.35, 0)
local DEFAULT_DURATION = 2
local RECENT_MESSAGE_COOLDOWN = 5

local SavedSounds = {}

function NotificationService.new()
	local self = setmetatable({}, NotificationService)

	self.MessageQueue = {}
	self.RecentMessages = {}
	self.ActiveTweens = {}

	self.IsRunningItem = false
	self.IsRunningMessage = false

	self.CurrentItemNotification = nil
	self.CurrentMessageNotification = nil

	self.CurrentItemEndFlag = false
	self.CurrentMessageEndFlag = false

	return self
end

-- ==================== QUEUE MANAGEMENT ====================

function NotificationService:AddToQueue(config)
	config.ID = HTTPService:GenerateGUID()

	if config.IsItem then
		self:AddItemToQueue(config)
	else
		self:AddMessageToQueue(config)
	end
end

function NotificationService:AddItemToQueue(config)
	-- If another item is already showing, end it immediately
	if self.CurrentItemNotification then self:ForceRemoveCurrentItem() end

	table.insert(self.ItemQueue, config)
	if not self.IsRunningItem then self:StartItemQueue() end
end

function NotificationService:AddMessageToQueue(config)
	local isGoldMessage = config.Title and config.Title == "Sell Notification"

	if not isGoldMessage and self:IsRecentMessage(config.Message) then
		return -- Skip duplicate non-gold messages
	end

	-- Add to recent messages to prevent duplicates
	if not isGoldMessage then self:AddRecentMessage(config.Message) end

	table.insert(self.MessageQueue, config)
	if not self.IsRunningMessage then self:StartMessageQueue() end
end

function NotificationService:IsRecentMessage(message)
	for _, recentMessage in ipairs(self.RecentMessages) do
		if recentMessage == message then return true end
	end
	return false
end

function NotificationService:AddRecentMessage(message)
	table.insert(self.RecentMessages, message)

	-- Clean up after cooldown
	task.delay(RECENT_MESSAGE_COOLDOWN, function()
		for i, msg in ipairs(self.RecentMessages) do
			if msg == message then
				table.remove(self.RecentMessages, i)
				break
			end
		end
	end)
end

-- ==================== NOTIFICATION CREATION ====================

function NotificationService:CreateNotification(config)
	local notification = NotificationBase:Clone()

	-- Set up basic UI elements
	self:SetupNotificationUI(notification, config)

	local notificationPosition = MESSAGE_POSITION

	-- print("config", config)

	if config.IsItem then
		if config.IsTutorial and nil then --Disabled for now
			notificationPosition = UDim2.fromScale(0.5, 0.685)
		end
	end

	-- Parent and position
	notification.Parent = HUDFrame
	notification.Position = notificationPosition
	notification.Visible = true
	notification.ZIndex = 1

	return notification
end

function NotificationService:SetupNotificationUI(notification, config)
	-- Set title and message
	local titleLabel = notification:FindFirstChild("Title")
	local messageLabel = notification:WaitForChild("Message")

	if titleLabel then
		titleLabel.Visible = true
		titleLabel.Text = config.Title or ""
	end

	messageLabel.Text = config.Message

	-- Set up item-specific elements
	if config.IsItem then
		self:SetupItemNotificationUI(notification, config)
	else
		local shadow = notification:FindFirstChild("Shadow")
		if shadow then
			shadow.ImageColor3 = config.Color or Color3.fromRGB(27, 27, 27)
		end
	end

	-- Handle warning styling
	if config.Title and string.find(string.lower(config.Title), "warning") then
		self:SetupWarningNotification(notification, config)
	end
end

function NotificationService:SetupItemNotificationUI(notification, config)
	local codexLabel = notification:FindFirstChild("Codex")
	local itemImage = notification:FindFirstChild("ItemBox")
		and notification.ItemBox:FindFirstChild("Icon")

	if codexLabel and config.NewItem then
		codexLabel.Text = "+ New Entry to Codex"
	end

	if itemImage and config.ItemName and Artifacts.Data[config.ItemName] then
		local itemData = Artifacts.Data[config.ItemName]
		itemImage.Image = itemData.ImageID

		-- Play rarity sound
		if itemData.Rarity then
			task.spawn(function()
				self:PlaySFX(itemData.Rarity)
			end)
		end

		-- Start item effects
		if itemData.Rarity and Artifacts.Rarities[itemData.Rarity] then
			self:StartItemEffects(
				notification,
				itemImage,
				Artifacts.Rarities[itemData.Rarity].Color
			)
		end
	end
end

function NotificationService:SetupWarningNotification(notification, config)
	notification.Size = UDim2.new(0.25, 0, 0.08, 0)

	-- Play warning sound
	local warnSound = SoundService.Master
		:FindFirstChild("UI")
		:FindFirstChild("NotEnoughMoney")
	if warnSound then warnSound:Play() end

	-- Warning animations
	self:PlayWarningAnimations(notification, config.Color)
end

-- ==================== ANIMATION & EFFECTS ====================

function NotificationService:ShowNotification(config)
	local notification = self:CreateNotification(config)

	-- Track current notification
	if config.IsItem then
		self.CurrentItemNotification = notification
		self.CurrentItemEndFlag = false
	else
		self.CurrentMessageNotification = notification
		self.CurrentMessageEndFlag = false
	end

	-- Animate in
	self:AnimateIn(notification, config)

	-- Wait for duration with interruption support
	local duration = config.Duration or DEFAULT_DURATION
	local elapsed = 0

	while elapsed < duration and not self:ShouldInterrupt(config.IsItem) do
		task.wait(0.05)
		elapsed += 0.05
	end

	-- Animate out
	self:AnimateOut(notification, config.IsItem)

	-- Cleanup
	if config.IsItem then
		self.CurrentItemNotification = nil
		self.CurrentItemEndFlag = false
	else
		self.CurrentMessageNotification = nil
		self.CurrentMessageEndFlag = false
	end
end

function NotificationService:AnimateIn(notification, config)
	if config.Title and string.find(string.lower(config.Title), "warning") then
		self:PlayWarningEntryAnimation(notification)
	else
		self:PlayStandardEntryAnimation(notification)
	end
end

function NotificationService:AnimateOut(notification, isItem)
	if self:ShouldInterrupt(isItem) then
		self:FastFadeOut(notification)
	else
		self:PopIn(notification)
	end
end

function NotificationService:ShouldInterrupt(isItem)
	return (isItem and self.CurrentItemEndFlag)
		or (not isItem and self.CurrentMessageEndFlag)
end

function NotificationService:PlayStandardEntryAnimation(notification)
	local tween = TweenService:Create(
		notification,
		TweenInfo.new(0.1, Enum.EasingStyle.Linear),
		{ Size = UDim2.new(0.3, 0, 0.1, 0) }
	)
	tween:Play()
	tween.Completed:Once(function()
		tween:Destroy()
	end)
end

function NotificationService:PlayWarningEntryAnimation(notification)
	local pulseTweenInfo =
		TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local pulseTween = TweenService:Create(notification, pulseTweenInfo, {
		Size = UDim2.new(0.3, 0, 0.1, 0),
	})
	pulseTween:Play()

	-- Add shake effect
	self:PlayShakeEffect(notification)
end

function NotificationService:PlayWarningAnimations(notification, color)
	local shadow = notification:FindFirstChild("Shadow")
	if not shadow then return end

	-- Flash effect
	local flash = TweenService:Create(
		shadow,
		TweenInfo.new(0.15, Enum.EasingStyle.Linear),
		{ ImageColor3 = color or Color3.fromRGB(255, 80, 80) }
	)
	local returnColor = TweenService:Create(
		shadow,
		TweenInfo.new(0.15, Enum.EasingStyle.Linear),
		{ ImageColor3 = color or Color3.new(0, 0, 0) }
	)

	flash:Play()
	flash.Completed:Once(function()
		returnColor:Play()
	end)
end

function NotificationService:PlayShakeEffect(notification)
	local originalPos = notification.Position

	task.spawn(function()
		for i = 1, 6 do
			local offset =
				UDim2.new(0, math.random(-6, 6), 0, math.random(-4, 4))
			notification.Position = originalPos + offset
			task.wait(0.05)
		end
		notification.Position = originalPos
	end)
end

function NotificationService:StartItemEffects(notification, icon, color)
	task.spawn(function()
		local sunburst1 = notification:FindFirstChild("Sunburst", true)
		local sunburst2 = notification:FindFirstChild("Sunburst2", true)

		if not (notification and sunburst1 and sunburst2) then return end

		sunburst1.ImageColor3 = color
		sunburst2.ImageColor3 = self:varyColor(color, 0.2)

		local baseSize = sunburst1.Size
		local baseIconPos = icon.Position
		local t = 0

		local conn
		conn = RunService.RenderStepped:Connect(function(dt)
			if not (notification and sunburst1 and sunburst2) then
				conn:Disconnect()
				return
			end

			t += dt

			-- Pulsing effect
			local scale1 = 1 + math.sin(t * 3) * 0.15
			local scale2 = 1 + math.sin(t * 3 + math.pi) * 0.15

			sunburst1.Size = UDim2.new(
				baseSize.X.Scale * scale1,
				0,
				baseSize.Y.Scale * scale1,
				0
			)
			sunburst2.Size = UDim2.new(
				baseSize.X.Scale * scale2,
				0,
				baseSize.Y.Scale * scale2,
				0
			)

			-- Rotation
			sunburst1.Rotation = (t * 90) % 360
			sunburst2.Rotation = (-t * 180) % 360

			-- Icon wobble
			local offsetScaleX = (math.noise(t * 1.2, 0) - 0.5) * 0.1
			local offsetScaleY = (math.noise(0, t * 1.2) - 0.5) * 0.1
			icon.Position = UDim2.new(
				baseIconPos.X.Scale + offsetScaleX,
				0,
				baseIconPos.Y.Scale + offsetScaleY,
				0
			)
		end)
	end)
end

-- ==================== QUEUE PROCESSING ====================

function NotificationService:StartItemQueue()
	self.IsRunningItem = true
	task.spawn(function()
		while #self.ItemQueue > 0 do
			local config = table.remove(self.ItemQueue, 1)
			self:ShowNotification(config)
			task.wait() -- Small delay between items
		end
		self.IsRunningItem = false
	end)
end

function NotificationService:StartMessageQueue()
	self.IsRunningMessage = true
	task.spawn(function()
		while #self.MessageQueue > 0 do
			local config = table.remove(self.MessageQueue, 1)
			self:ShowNotification(config)
			task.wait() -- Small delay between messages
		end
		self.IsRunningMessage = false
	end)
end

-- ==================== UTILITY FUNCTIONS (keep existing) ====================

function NotificationService:Flush()
	table.clear(self.ItemQueue)
	table.clear(self.MessageQueue)
	table.clear(self.RecentMessages)

	if self.CurrentMessageNotification then self:ForceRemoveCurrentMessage() end
	if self.CurrentItemNotification then self:ForceRemoveCurrentItem() end
end

function NotificationService:Pause()
	self.Paused = true
end

function NotificationService:Resume()
	self.Paused = false
end

function NotificationService:ForceRemoveCurrentItem()
	if self.CurrentItemNotification then
		self:FastFadeOut(self.CurrentItemNotification)
		self.CurrentItemNotification = nil
	end
	self.CurrentItemEndFlag = true
end

function NotificationService:ForceRemoveCurrentMessage()
	if self.CurrentMessageNotification then
		self:FastFadeOut(self.CurrentMessageNotification)
		self.CurrentMessageNotification = nil
	end
	self.CurrentMessageEndFlag = true
end

function NotificationService:PlaySFX(
	sound_name: string,
	pitch: (number | "random")?
) -- allows for a unique pitch every time.
	local Sound: Sound = SavedSounds[sound_name]
		or SoundService.Master:FindFirstChild(sound_name, true)
	if not Sound then return end

	if pitch then
		-- Apply a pitch sound effect momentarily.
		local pitch_modifier = Sound:FindFirstChildOfClass(
			"PitchShiftSoundEffect"
		) or Instance.new("PitchShiftSoundEffect")
		pitch_modifier.Parent = Sound

		pitch_modifier.Octave = (
			pitch == "random" and 1 + (math.random(1, 10) * 0.1)
		) or pitch -- Handle "random" pitch or solid pitch
	end

	Sound:Play()

	Sound.Stopped:Once(function()
		local pitchSoundEffect =
			Sound:FindFirstChildOfClass("PitchShiftSoundEffect")
		if pitchSoundEffect then pitchSoundEffect:Destroy() end
	end)
end
function NotificationService:PopIn(UIElement: Frame)
	local ActiveTweens = self.ActiveTweens
	if ActiveTweens[UIElement] then
		repeat
			task.wait()
		until not ActiveTweens[UIElement]
	end
	ActiveTweens[UIElement] = true

	local originalSize = UIElement.Size
	local tweeni = TweenInfo.new(0.45, Enum.EasingStyle.Quad)

	local tween1 =
		TweenService:Create(UIElement, tweeni, { Size = UDim2.new(0, 0, 0, 0) })
	local tween2 = TweenService:Create(UIElement, tweeni, { Transparency = 1 })

	local uiConstraint = UIElement:FindFirstChildOfClass("UISizeConstraint")
	if uiConstraint then uiConstraint:Destroy() end

	local aspectRatio =
		UIElement:FindFirstChildOfClass("UIAspectRatioConstraint")
	if aspectRatio then aspectRatio:Destroy() end

	tween1:Play()
	tween2:Play()
	tween1.Completed:Wait()

	UIElement:Destroy()
	ActiveTweens[UIElement] = nil
end

function NotificationService:DirectionalPopOut(
	UIElement: Frame,
	X: number,
	Y: number
)
	if self.ActiveTweens[UIElement] then
		repeat
			task.wait()
		until not self.ActiveTweens[UIElement]
	end
	self.ActiveTweens[UIElement] = true

	local originalSize = UIElement.Size
	UIElement.Size =
		UDim2.new(originalSize.X.Scale * X, 0, originalSize.Y.Scale * Y, 0)
	local tweeni = TweenInfo.new(0.3, Enum.EasingStyle.Quad)
	local tween =
		TweenService:Create(UIElement, tweeni, { Size = originalSize })

	local UIAspectRatioConstraint =
		UIElement:FindFirstChildOfClass("UIAspectRatioConstraint")
	local UISizeConstraint = UIElement:FindFirstChildOfClass("UISizeConstraint")
	if UIAspectRatioConstraint then
		UIAspectRatioConstraint.Parent = workspace
	end
	if UISizeConstraint then UISizeConstraint.Parent = workspace end

	tween:Play()
	tween.Completed:Wait()

	if UIAspectRatioConstraint then
		UIAspectRatioConstraint.Parent = UIElement
	end
	if UISizeConstraint then UISizeConstraint.Parent = UIElement end

	tween:Destroy()
	self.ActiveTweens[UIElement] = nil
end

function NotificationService:FastFadeOut(notification)
	if not notification or not notification.Parent then return end

	-- cancel any active tween
	if self.ActiveTweens[notification] then
		self.ActiveTweens[notification] = nil
	end

	-- quick fade/scale tween (0.1s)
	local tweenInfo =
		TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goals = { Size = UDim2.fromScale(0, 0) }
	local tween = TweenService:Create(notification, tweenInfo, goals)
	tween:Play()
	tween.Completed:Wait()

	notification:Destroy()
end

function NotificationService:DirectionalPopIn(
	UIElement: Frame,
	X: number,
	Y: number
)
	if self.ActiveTweens[UIElement] then
		repeat
			task.wait()
		until not self.ActiveTweens[UIElement]
	end
	self.ActiveTweens[UIElement] = true

	local originalSize = UIElement.Size
	local tweeni = TweenInfo.new(0.3, Enum.EasingStyle.Quad)
	local tween = TweenService:Create(UIElement, tweeni, {
		Size = UDim2.new(
			originalSize.X.Scale * X,
			0,
			originalSize.Y.Scale * Y,
			0
		),
	})

	local UIAspectRatioConstraint =
		UIElement:FindFirstChildOfClass("UIAspectRatioConstraint")
	local UISizeConstraint = UIElement:FindFirstChildOfClass("UISizeConstraint")
	if UIAspectRatioConstraint then
		UIAspectRatioConstraint.Parent = workspace
	end
	if UISizeConstraint then UISizeConstraint.Parent = workspace end

	tween:Play()
	tween.Completed:Wait()

	if UIAspectRatioConstraint then
		UIAspectRatioConstraint.Parent = UIElement
	end
	if UISizeConstraint then UISizeConstraint.Parent = UIElement end
	tween:Destroy()
	self.ActiveTweens[UIElement] = nil
	UIElement.Size = originalSize
end

function NotificationService:PopOut(UIElement: Frame)
	local ActiveTweens = self.ActiveTweens
	if ActiveTweens[UIElement] then
		repeat
			task.wait()
		until not ActiveTweens[UIElement]
	end
	ActiveTweens[UIElement] = true

	local uiConstraint = UIElement:FindFirstChildOfClass("UISizeConstraint")
	if uiConstraint then uiConstraint:Destroy() end

	local originalSize = UIElement.Size
	UIElement.Size = UDim2.new(0, 0, 0, 0)
	local tweeni = TweenInfo.new(0.45, Enum.EasingStyle.Quad)
	local tween =
		TweenService:Create(UIElement, tweeni, { Size = originalSize })
	tween:Play()
	tween.Completed:Wait()

	ActiveTweens[UIElement] = nil
end

function NotificationService:varyColor(c: Color3, variation: number)
	local r = math.clamp(c.R + (math.random() - 0.5) * 2 * variation, 0, 1)
	local g = math.clamp(c.G + (math.random() - 0.5) * 2 * variation, 0, 1)
	local b = math.clamp(c.B + (math.random() - 0.5) * 2 * variation, 0, 1)
	return Color3.new(r, g, b)
end

return NotificationService
