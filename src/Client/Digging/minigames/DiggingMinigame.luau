local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local AddConditionTexture =
	require(ReplicatedStorage.Shared.Artifacts.AddConditionTexture)
local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local CameraController =
	require(StarterPlayer.StarterPlayerScripts.Client.CameraController)
local EnableArtifactModifier =
	require(ReplicatedStorage.Shared.Artifacts.EnableArtifactModifier)
local ExcaliburMinigame = require(
	StarterPlayer.StarterPlayerScripts.Client.Digging.minigames.ExcaliburMinigame
)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local Shovels = require(ReplicatedStorage.Shared.Shovels)
local debounce = require(ReplicatedStorage.Vendor.FnUtil.debounce)
local toggleEmitterEnabled =
	require(ReplicatedStorage.Vendor.toggleEmitterEnabled)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)

local DiggingBillboardTemplate = ReplicatedStorage.Assets.UI.DiggingBillboard
-- local ExcavatingBillboardTemplate =
-- 	ReplicatedStorage.Resources["UI Assets"]:WaitForChild("ExcavatingBillboard")

local DigRadialTapSuccess =
	ReplicatedStorage.Assets.Animations.DigRadialTapSuccess

local player = Players.LocalPlayer

local DiggingMinigame = {}
local rng: Random = Random.new()

type DiggingSession = {
	jan: {},
	artifactInfo: { Name: string },
	progress: number,
	shovelInfo: { Power: number },
	billboard: BillboardGui,
}

local function createBillboardUI(session)
	if not session or not session.artifactInfo then return end
	local template = DiggingBillboardTemplate:Clone()
	template.Name = "ExcavatingBillboard_Client"
	template.Enabled = true

	-- attach to a Root placeholder model part if we spawn a local model; caller should parent appropriately
	template:SetAttribute("Owner", Players.LocalPlayer.Name)
	template.Parent = session.model.PrimaryPart
	-- init quicktime values
	if template:FindFirstChild("QuickTimeUI") then
		template.QuickTimeUI.Center.ProgressLabel.Text = "0%"
		template.QuickTimeUI.GroupTransparency = 1

		TweenService:Create(
			template.QuickTimeUI,
			TweenInfo.new(0.6),
			{ GroupTransparency = 0 }
		):Play()
	end

	local scope = session.scope

	scope:Hydrate(template.QuickTimeUI.Center) {
		Size = session.popSpring,
	}

	scope:Hydrate(template.QuickTimeUI.Center.ProgressBar.Bar) {
		Size = scope:Computed(function(use)
			return UDim2.fromScale(
				1,
				use(session.percentSpring) / session.Endurance
			)
		end),
	}

	scope:Hydrate(template.QuickTimeUI.Center.ProgressLabel) {
		Text = scope:Computed(function(use)
			return `{math.max(
				0,
				math.round(
					100 * (use(session.percentSpring) / session.Endurance)
				)
			)}%`
		end),
		TextColor3 = session.hitSpring,
	}

	scope:Hydrate(template.QuickTimeUI.Center.Ticker) {
		ImageColor3 = session.tickerColorSpring,
	}

	return template
end

local function createLocalArtifactModel(session)
	local artifactName = session.artifactInfo.Name

	local template = Artifacts:GetModel(artifactName, true)
	if not template then return nil end
	local clone: any = template:Clone()
	-- ensure PrimaryPart

	for _, v in clone:GetDescendants() do
		if v:IsA("BasePart") then v.CanCollide = false end
	end

	if not clone.PrimaryPart then
		clone.PrimaryPart = clone:FindFirstChild("Root")
			or clone:FindFirstChildWhichIsA("BasePart")
	end
	session.scope:Observer(session.percentSpring):onBind(function()
		clone:PivotTo(
			(session.groundCFrame - Vector3.yAxis)
				+ Vector3.yAxis
					* (Fusion.peek(session.percentSpring) / session.Endurance)
					* 3
		)
	end)
	clone.Parent = workspace -- local-only visuals

	EnableArtifactModifier(clone, session.artifactInfo)
	AddConditionTexture(clone, session.artifactInfo)

	-- EnableArtifactModifier(clone, session.artifactInfo)

	-- if SetCollision then SetCollision(clone, false) end
	return clone
end

local function createMound(session, groundCFrame)
	local mound = ReplicatedStorage.Assets.VFX.Mound:Clone() :: Model
	mound.Parent = workspace
	mound.Name = player.Name .. "Mound"

	mound.PrimaryPart.CFrame = groundCFrame

	-- local root = session.model:FindFirstChild("Root")

	for _, v in mound:GetDescendants() do
		if v:IsA("BasePart") then v.Color = session.ground.Color end
	end

	session.scope:Observer(session.percentSpring):onBind(function()
		mound:ScaleTo(
			0.14
				+ 0.11
					* (Fusion.peek(session.percentSpring) / session.Endurance)
		)
	end)

	return mound
end

local function getGround(cframe)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = CollectionService:GetTagged("Ground")

	local ray = workspace:Raycast(
		cframe.Position + Vector3.yAxis * 4,
		Vector3.new(0, -5, 0),
		params
	)
	if not ray then return end

	return ray.Instance
end

local function isAngleInRange(
	angle: number,
	start: number,
	size: number
): boolean
	-- Normalize all angles to 0–360
	angle = angle % 360
	start = start % 360

	-- Compute the end of the range
	local finish = (start + size) % 360

	if size >= 360 then
		return true -- range covers everything
	end

	if start < finish then
		-- Normal case (no wraparound)
		return angle >= start and angle <= finish
	else
		-- Wrapped case (e.g. start=350, finish=20)
		return angle >= start or angle <= finish
	end
end

local function spawnNotification(
	session,
	text: string,
	textColor: Color3,
	options: {
		animateEntrance: boolean?,
		lifetime: number?,
	}
)
	options = {
		animateEntrance = options.animateEntrance or false,
		lifetime = options.lifetime or 1,
	}

	local perfectTemplate = ReplicatedStorage.Assets.UI.Perfect
	if not perfectTemplate then return end

	local notification = perfectTemplate:Clone() :: BillboardGui
	local label = notification:FindFirstChildOfClass("TextLabel")
	if not notification or not label then return end

	if session.lastNotif then session.lastNotif:Destroy() end
	session.lastNotif = notification

	-- Set text and styling
	label.Text = text
	label.TextColor3 = textColor
	label.Rotation = rng:NextInteger(-30, 30)

	-- Offset randomness so multiple notifications don't stack
	local baseOffset = Vector3.new(0, 3, 0)
	local randomOffset = Vector3.new(
		rng:NextNumber(-2, 2),
		rng:NextNumber(-1, 1),
		rng:NextNumber(-1, 1)
	)

	-- Attach safely to billboard or character head
	local validParent = false
	if session.billboard and session.billboard.Parent then
		notification.Parent = session.billboard.Parent
		notification.StudsOffset = session.billboard.StudsOffset
			+ baseOffset
			+ randomOffset
		validParent = true
	elseif player.Character then
		local head = player.Character:FindFirstChild("Head")
		if head then
			notification.Parent = head
			notification.Adornee = head
			notification.StudsOffset = Vector3.new(3, 2, 0) + randomOffset
			validParent = true
		end
	end

	if not validParent then
		notification:Destroy()
		return
	end

	label.TextTransparency = 1
	TweenService:Create(label, TweenInfo.new(0.2), { TextTransparency = 0 })
		:Play()

	-- Auto-destroy after some time (default 1 sec)
	task.delay(options.lifetime, function()
		TweenService:Create(label, TweenInfo.new(1), { TextTransparency = 1 })
			:Play()
		task.wait(1)
		if notification and notification.Parent then notification:Destroy() end
	end)

	return notification
end

local Vfx = ReplicatedStorage.Assets.VFX.DiggingVFX

local function smokeVFX(session)
	local rootPartOrScale = session.model:FindFirstChild("Root")

	local percentage = (Fusion.peek(session.progress) / session.Endurance)

	local index = math.clamp(math.floor(percentage * 5), 1, 5)
	local searchName = tostring(index)

	-- If this artifact is a Halloween artifact, prefer a Halloween-specific VFX

	local vfxModel
	--print(isHalloween,  session.artifactData.Digsite)
	if not vfxModel then vfxModel = Vfx.Smokes:FindFirstChild(searchName) end
	if not vfxModel then return end

	local vfxClone = vfxModel:Clone()
	vfxClone:PivotTo(session.groundCFrame + Vector3.yAxis * 2.5)
	vfxClone.Transparency = 1
	vfxClone.Anchored = true
	vfxClone.CanCollide = false
	vfxClone.Size = rootPartOrScale.Size / 2
	vfxClone.Parent = workspace

	local clampedPercentage = math.clamp(percentage, 0, 100)
	local normalized = clampedPercentage / 100
	local defaultEmitCount = math.floor(5 + normalized * 15)

	for _, emitter in vfxClone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then continue end
		-- emitter.Lifetime = NumberRange.new(1 + normalized * 0.5)
		-- emitter.Speed = NumberRange.new(2 + normalized * 4)
		-- emitter.Rate = 0

		local emitCount = emitter:GetAttribute("EmitCount") or defaultEmitCount
		emitter:Emit(emitCount)
	end

	task.delay(3, function()
		if vfxClone then vfxClone:Destroy() end
	end)
end

local function finishVFX(session)
	local vfxClone =
		ReplicatedStorage.Assets.VFX.DiggingVFX.FinishEffect:Clone()
	vfxClone:PivotTo(session.groundCFrame)
	vfxClone.Parent = workspace

	for _, emitter in vfxClone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then continue end
		local emitCount = emitter:GetAttribute("EmitCount") or 4
		emitter:Emit(emitCount)
	end

	task.delay(3, function()
		if vfxClone then vfxClone:Destroy() end
	end)
end

local function rarityVFX(session)
	local rootPartOrScale = session.model:FindFirstChild("Root")

	local percentage = (Fusion.peek(session.progress) / session.Endurance)

	local vfxFold = Vfx.Rarities:FindFirstChild(session.artifactData.Rarity)
	if not vfxFold then return end

	local vfxModel = vfxFold:FindFirstChild("Burst")
	if not vfxModel then return end

	local vfxClone = vfxModel:Clone()
	vfxClone:PivotTo(session.groundCFrame + Vector3.yAxis * 2.5)
	vfxClone.Transparency = 1
	vfxClone.Anchored = true
	vfxClone.CanCollide = false
	vfxClone.Size = rootPartOrScale.Size / 2
	vfxClone.Parent = workspace

	local clampedPercentage = math.clamp(percentage, 0, 100)
	local normalized = clampedPercentage / 100
	local defaultEmitCount = math.floor(5 + normalized * 15)

	for _, emitter in vfxClone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then continue end
		-- emitter.Lifetime = NumberRange.new(1 + normalized * 0.5)
		-- emitter.Speed = NumberRange.new(2 + normalized * 4)
		-- emitter.Rate = 0

		local emitCount = emitter:GetAttribute("EmitCount") or defaultEmitCount
		emitter:Emit(emitCount)
	end

	task.delay(3, function()
		if vfxClone then vfxClone:Destroy() end
	end)
end

local function sustainedRarityVFX(session)
	local vfxFold = Vfx.Rarities:FindFirstChild(session.artifactData.Rarity)
	if not vfxFold then return end

	local vfxModel = vfxFold:FindFirstChild("Sustained")
	if not vfxModel then return end

	local vfxClone = vfxModel:Clone()
	toggleEmitterEnabled(vfxClone, false)
	session.jan:Add(function()
		toggleEmitterEnabled(vfxClone, false)
		Debris:AddItem(vfxClone, 3)
	end)

	vfxClone:PivotTo(session.groundCFrame + Vector3.yAxis * 2.5)
	-- vfxClone.Transparency = 1
	-- vfxClone.Anchored = true
	-- vfxClone.CanCollide = false
	-- vfxClone.Size = rootPartOrScale.Size / 2
	vfxClone.Parent = workspace

	toggleEmitterEnabled(vfxClone, true)

	return vfxClone
end

local function modifierVFX(session)
	local percentage = (Fusion.peek(session.progress) / session.Endurance)

	local modifierFold =
		Vfx.Modifiers:FindFirstChild(session.artifactInfo.Modifier)
	if not modifierFold then return end

	local vfxModel = modifierFold:FindFirstChild("Burst")
	if not vfxModel then return end

	local vfxClone = vfxModel:Clone()
	vfxClone:PivotTo(session.groundCFrame + Vector3.yAxis * 2.5)
	-- vfxClone.Transparency = 1
	-- vfxClone.Anchored = true
	-- vfxClone.CanCollide = false
	-- vfxClone.Size = rootPartOrScale.Size / 2
	vfxClone.Parent = workspace

	local clampedPercentage = math.clamp(percentage, 0, 100)
	local normalized = clampedPercentage / 100
	local defaultEmitCount = math.floor(5 + normalized * 15)

	for _, emitter in vfxClone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then continue end
		-- emitter.Lifetime = NumberRange.new(1 + normalized * 0.5)
		-- emitter.Speed = NumberRange.new(2 + normalized * 4)
		-- emitter.Rate = 0

		local emitCount = emitter:GetAttribute("EmitCount") or defaultEmitCount
		emitter:Emit(emitCount)
	end

	task.delay(3, function()
		if vfxClone then vfxClone:Destroy() end
	end)
end

local function pulseEffect(scope, color)
	local ui = ReplicatedStorage.Assets.UI.PulseEffect:Clone()

	ui.CanvasGroup.GroupTransparency = 1
	ui.CanvasGroup.GroupColor3 = color

	local spring = scope:Spring(scope:Value(1), 10, 1)
	scope:Hydrate(ui.CanvasGroup) {
		GroupTransparency = scope:Computed(function(use)
			return math.clamp(use(spring), 0, 1)
		end),
	}

	spring:addVelocity(-20)
	-- task.delay(0.1, )

	ui.Enabled = true

	ui.Parent = player.PlayerGui
	task.delay(0.2, function()
		ui:Destroy()
	end)
end

local scope = Fusion.scoped(Fusion)
local autoDigEnabled = scope:Value(false)
local autoDig = useAttribute(scope, player, "AutoDig")
local permAutoDig = useAttribute(scope, player, "PermanentAutoDig")

local autoDigAvailable = scope:Computed(function(use)
	local _autoDig = use(autoDig)
	return use(permAutoDig) ~= nil or (_autoDig and _autoDig > 0)
end)

local ui = player.PlayerGui:WaitForChild("UI")

scope:Hydrate(ui.HUD.AutoDigToggle) {
	[Fusion.OnEvent("Activated")] = function()
		autoDigEnabled:set(not Fusion.peek(autoDigEnabled))
	end,
	Visible = scope:Computed(function(use)
		return use(autoDigAvailable)
	end),
}

scope:Hydrate(ui.HUD.AutoDigToggle.AutoDigLabel) {
	Text = scope:Computed(function(use)
		local status = if use(autoDigEnabled)
			then `<font color="#00FF21">On</font>`
			else `<font color="#FF0021">Off</font>`

		return `Auto Dig: {status}`
	end),
}

DiggingMinigame.Start = function(artifactInfo, equippedShovel, cframe, Digging)
	local ground = getGround(cframe)
	if not ground then return end

	-- local artifactModel = Artifacts:GetModel(artifactInfo.Name)
	local artifactData = Artifacts.Data[artifactInfo.Name]
	local shovelData = Shovels.Data[equippedShovel]

	local session = {
		jan = Janitor.new(),
		Digging = Digging,
		groundCFrame = cframe,
		rotationDirection = 1,
		rotation = 0,
		rotSpeed = 1 / 1.5,
		startSuccessRot = 0,
		successAngleSize = 90,
		critAngleSize = 25,
		comboCount = 0,

		ground = ground,
	}

	session.artifactInfo = artifactInfo
	session.artifactData = artifactData
	session.shovelInfo = shovelData

	local rarityData = Artifacts.Rarities[session.artifactData.Rarity]
	session.Endurance = session.artifactData.Endurance
	session.decay = rarityData.Decay / 100
	session.rarityColor = rarityData.Color

	local scope = Fusion.scoped(Fusion)
	session.scope = scope
	session.jan:Add(scope, "doCleanup")
	session.progress = scope:Value(0.3 * session.Endurance)
	session.percentSpring = scope:Spring(session.progress, 25, 0.5)
	session.hitSpring =
		scope:Spring(scope:Value(Color3.fromRGB(255, 255, 255)), 10, 1)

	session.model = session.jan:Add(createLocalArtifactModel(session))
	session.tickerColorSpring =
		scope:Spring(scope:Value(Color3.fromRGB(255, 255, 255)), 10, 1)

	session.popSpring =
		scope:Spring(scope:Value(UDim2.fromScale(1, 1)), 15, 0.5)
	session.billboard = session.jan:Add(createBillboardUI(session))
	session.mound = session.jan:Add(createMound(session, session.groundCFrame))
	session.grace = 0.4

	-- local controller = CameraController.new()
	-- controller:Init()
	-- session.CameraController = controller

	session.jan:Add(
		RunService.RenderStepped:Connect(function(dt)
			DiggingMinigame.Update(session, dt)
		end),
		"Disconnect",
		"UpdateLoop"
	)

	-- DiggingMinigame.createTargetSpots(session)
	DiggingMinigame.updateTargetSpot(session)

	local character = player.Character
	local humanoid = character:FindFirstChild("Humanoid")
	session.jan:Add(function()
		humanoid.WalkSpeed = 18
	end)
	if humanoid then humanoid.WalkSpeed = 0 end

	session.jan:Add(
		humanoid.Jumping:Connect(function()
			session.jan:Cleanup()
		end),
		"Disconnect"
	)

	task.spawn(function()
		PlaySFX("DigDirt")
		Animations.LoadAnimation(
			DigRadialTapSuccess,
			Enum.AnimationPriority.Action2,
			nil,
			nil,
			true
		)
	end)

	rarityVFX(session)
	modifierVFX(session)
	sustainedRarityVFX(session)

	if
		session.shovelInfo.Power >= 27
			and session.artifactData.Rarity == "Common"
		or session.shovelInfo.Power >= 35
			and (session.artifactData.Rarity == "Common" or session.artifactData.Rarity == "Uncommon")
	then
		DiggingMinigame.Success(session)
		return
	end

	return session
end

DiggingMinigame.updateTargetSpot = function(session)
	local billboard = session.billboard
	if not billboard or not billboard.Parent then return end

	local rot = session.rotation
	-- local dir = session.rotationDirection
	local size = session.successAngleSize

	local availableArc = 360 - 2 * size

	if availableArc <= 0 then
		-- Fallback if success angle is too large
		session.startSuccessRot = (rot + 180) % 360
	else
		-- Place the region in the opposite direction with some offset
		local baseAngle = (rot + 180) % 360 -- Direct opposite

		-- Add random offset within available arc, ensuring we don't overlap with forbidden zone
		local maxOffset = availableArc / 2 - size / 2
		local offset = rng:NextNumber(-maxOffset, maxOffset)

		session.startSuccessRot = (baseAngle + offset) % 360
	end

	-- Update UI elements (your existing code)
	billboard.QuickTimeUI.Center.Skill.Rotation = session.startSuccessRot + 90
	billboard.QuickTimeUI.Center.Skill.SkillCheckClip.SkillCheck.Rotation = -180
		+ session.successAngleSize

	billboard.QuickTimeUI.Center.Bonus.Rotation = session.startSuccessRot
		+ session.successAngleSize / 2
		- session.critAngleSize / 2
		+ 90
	billboard.QuickTimeUI.Center.Bonus.SkillCheckClip.SkillCheck.Rotation = -180
		+ session.critAngleSize
end

DiggingMinigame.onClick = debounce(function(session)
	if session.finished then return end
	if session.grace > 0 then return end
	if session.pauseTimer and session.pauseTimer > 0 then return end
	if not session.billboard or not session.billboard.Parent then return end

	-- print(session.rotation, session.targetRotation)
	-- print(rotation, baseRot)

	task.spawn(function()
		PlaySFX("DigDirt")
		Animations.LoadAnimation(
			DigRadialTapSuccess,
			Enum.AnimationPriority.Action2,
			nil,
			nil,
			true
		)
	end)

	local isHit = false
	local isCrit = false

	local rot = session.rotation
	local start = session.startSuccessRot
	local successSize = session.successAngleSize
	local critSize = session.critAngleSize

	if isAngleInRange(rot, start, successSize) then isHit = true end

	if
		isAngleInRange(rot, start + successSize / 2 - critSize / 2, critSize)
	then
		isCrit = true
	end

	local digBuff = player:GetAttribute("DigPower") ~= nil
	local damage = session.shovelInfo.Damage or 1

	if isHit then
		CameraController:TweenZoom(
			0.2 + (0.4 * session.comboCount),
			0.08 + (0.2 * session.comboCount),
			0.12 + (0.32 * session.comboCount)
		)
		task.delay(0.1, function()
			CameraController:TweenZoom(-0.2, 0.15, 0.2)
		end)

		if isCrit then
			session.progress:set(
				math.clamp(
					Fusion.peek(session.progress)
						+ 1.5 * damage * (digBuff and 2 or 1),
					0,
					session.Endurance
				)
			)

			session.tickerColorSpring:setPosition(Color3.fromRGB(0, 255, 0))
			session.hitSpring:setPosition(Color3.fromRGB(0, 255, 0))
			pulseEffect(session.scope, session.rarityColor)

			PlaySFX("DigHit")
			-- print("dig hit")

			session.comboCount += 1

			local labelText = (session.comboCount == 1) and "Perfect!"
				or `Perfect! {session.comboCount}x`
			spawnNotification(session, labelText, Color3.fromRGB(0, 255, 0), {
				animateEntrance = true,
				lifetime = 2,
			})

			session.rotSpeed = 1 / (1.5 - (1.5 * session.comboCount * 0.05))
		else
			-- NORMAL HIT
			session.progress:set(
				math.clamp(
					Fusion.peek(session.progress)
						+ 1 * damage * (digBuff and 2 or 1),
					0,
					session.Endurance
				)
			)

			session.hitSpring:setPosition(Color3.fromRGB(0, 255, 0))

			PlaySFX("Minigame Perfect")

			spawnNotification(session, "Good!", Color3.fromHex("f5ed05"), {
				animateEntrance = true,
				lifetime = 1.5,
			})
			session.comboCount = 0
			session.rotSpeed = 1 / 1.5
		end
	else
		local baseValue = session.Endurance
		local penalty = Artifacts.Rarities[session.artifactData.Rarity].Penality

		session.progress:set(
			math.clamp(
				Fusion.peek(session.progress)
					- baseValue * (penalty or math.random(5, 10) / 100),
				0,
				session.Endurance
			)
		)

		pulseEffect(session.scope, Color3.fromRGB(117, 0, 0))
		session.tickerColorSpring:setPosition(Color3.fromRGB(255, 0, 0))
		session.hitSpring:setPosition(Color3.fromRGB(255, 0, 0))

		PlaySFX("Error")

		CameraController:AddShake(0.6, 1.0, 0.3)

		spawnNotification(session, "Miss!", Color3.fromRGB(255, 0, 0), {
			animateEntrance = true,
			lifetime = 1,
		})

		session.comboCount = 0
		session.rotSpeed = 1 / 1.5

		session.pauseTimer = 1
	end

	smokeVFX(session)

	session.popSpring:addVelocity(UDim2.fromScale(4.5, 4.5))
	if Fusion.peek(session.progress) >= session.Endurance then
		print("Artifact fully excavated!")
		DiggingMinigame.Success(session)
		return
	end

	session.rotationDirection *= -1
	DiggingMinigame.updateTargetSpot(session)
end)

local function updateUI(session, dt)
	session.rotation = (
		session.rotation
		+ dt * 360 * session.rotSpeed * session.rotationDirection
	) % 360
	session.billboard.QuickTimeUI.Center.Ticker.Rotation = session.rotation

	if Fusion.peek(autoDigAvailable) and Fusion.peek(autoDigEnabled) then
		local rot = session.rotation
		local start = session.startSuccessRot
		local successSize = session.successAngleSize
		-- local critSize = session.critAngleSize

		-- if autoCrit then
		-- 	if
		-- 		isAngleInRange(
		-- 			rot,
		-- 			start + successSize / 2 - critSize / 2,
		-- 			critSize
		-- 		)
		-- 	then
		-- 		DiggingMinigame.onClick(session)
		-- 	end
		-- else
		if isAngleInRange(rot, start, successSize) then
			DiggingMinigame.onClick(session)
		end
		-- end
	end
end

DiggingMinigame.Update = function(session, dt)
	if session.finished then return end
	if session.grace > 0 then
		session.grace -= dt
		return
	end

	if session.pauseTimer and session.pauseTimer > 0 then
		session.pauseTimer -= dt
		-- updateUI(session, dt)
		return -- stop updating rotation and progress drain during pause
	end

	session.progress:set(
		math.clamp(
			Fusion.peek(session.progress)
				- dt * session.Endurance * session.decay,
			0,
			session.Endurance
		)
	)
	if Fusion.peek(session.progress) <= 0 then
		DiggingMinigame.Failure(session)
		return
	end

	updateUI(session, dt)
end

DiggingMinigame.Success = debounce(function(session)
	if session.artifactInfo.Name == "Excalibur" then
		session.jan:Remove("UpdateLoop")
		session.billboard:Destroy()
		session.Digging.loadNext(ExcaliburMinigame)
		return
	end

	session.finished = true

	finishVFX(session)

	if
		Artifacts.RarityOrderLUT[session.artifactData.Rarity]
		<= Artifacts.RarityOrderLUT["Rare"]
	then
		PlaySFX("RareBelow")
	else
		PlaySFX("EpicAbove")
	end

	if Fusion.peek(autoDigAvailable) and Fusion.peek(autoDigEnabled) then
		local EndDigRF = Net:RemoteFunction("EndDig")
		EndDigRF:InvokeServer(true)
	else
		local EndDigRE = Net:RemoteEvent("EndDig")
		EndDigRE:FireServer(true)
	end

	session.jan:Cleanup()

	if Fusion.peek(autoDigAvailable) and Fusion.peek(autoDigEnabled) then
		task.wait(0.05)
		session.Digging.startNewSession(true)
	end
end)

DiggingMinigame.Failure = function(session)
	local EndDigRE = Net:RemoteEvent("EndDig")
	EndDigRE:FireServer()
	CameraController:AddShake(0.6, 1.0, 0.3)
	PlaySFX("Error")
	session.Digging.setCooldown(1)
	session.jan:Cleanup()
	spawnNotification(session, "FAIL!", Color3.fromRGB(255, 8, 8), {
		lifetime = 2,
	})
end

return DiggingMinigame
