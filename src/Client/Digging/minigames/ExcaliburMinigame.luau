local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterPlayer = game:GetService("StarterPlayer")
local TweenService = game:GetService("TweenService")

local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local CameraController =
	require(StarterPlayer.StarterPlayerScripts.Client.CameraController)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local useAttribute = require(ReplicatedStorage.Vendor.FusionUtil.useAttribute)

-- local Animations =
-- require(StarterPlayer.StarterPlayerScripts.GlobalModules.Animations)
-- local Excalibur =
-- require(StarterPlayer.StarterPlayerScripts.GlobalModules.Excalibur)

-- local ExcavatingBillboardTemplate =
-- ReplicatedStorage.Resources["UI Assets"]:WaitForChild("ExcavatingBillboard")
-- local ArtifactFolder = ReplicatedStorage.Assets:WaitForChild("Artifacts")

local scope = Fusion.scoped(Fusion)

local player = Players.LocalPlayer

local ExcaliburMinigame = {}

type DiggingSession = {
	jan: {},
	artifactInfo: { Name: string },
	progress: number,
	shovelInfo: { Power: number },
	billboard: BillboardGui,
}

local function createUI(session)
	if not session or not session.artifactInfo then return end

	local gui = player.PlayerGui.UI.HUD.Minigames.WorthyBar

	local worthyBar = gui:Clone()
	worthyBar.Visible = true
	worthyBar.Parent = gui.Parent

	local scope = session.scope

	scope:Hydrate(worthyBar.IconBladeProgress.UIGradient) {
		Offset = scope:Computed(function(use)
			return Vector2.new(use(session.percentSpring) / 100, 0)
		end),
	}

	return worthyBar
end

-- local function getGround()
-- 	local g = player.Character:WaitForChild("HumanoidRootPart").CFrame

-- 	local GroundFolder = workspace:WaitForChild("MAP"):WaitForChild("Grounds")
-- 	local params = RaycastParams.new()
-- 	params.FilterType = Enum.RaycastFilterType.Include
-- 	params.FilterDescendantsInstances = { GroundFolder }

-- 	local ray = workspace:Raycast(g.Position, Vector3.new(0, -5, 0), params)
-- 	if not ray then return end

-- 	return CFrame.new(ray.Position) * g.Rotation
-- end

-- local AnimationsFolder = ReplicatedStorage.Resources
-- 	:WaitForChild("Assets")
-- 	:WaitForChild("Animations")
local PullingExcalibur =
	ReplicatedStorage.Assets.Animations:WaitForChild("ExcaliburPulling")
local FinalPullExcalibur =
	ReplicatedStorage.Assets.Animations:WaitForChild("ExcaliburPull")
local ExcaliburStartPull =
	ReplicatedStorage.Assets.Animations:WaitForChild("ExcaliburStart")

ExcaliburMinigame.Start = function(session)
	local scope = Fusion.scoped(Fusion)
	session.scope = scope
	session.jan:Add(scope, "doCleanup")
	session.progress = scope:Value(10)
	session.percentSpring = scope:Spring(session.progress, 50, 1)

	session.ui = session.jan:Add(createUI(session))

	session.jan:Add(
		RunService.RenderStepped:Connect(function(dt)
			ExcaliburMinigame.Update(session, dt)
		end),
		"Disconnect"
	)
	session.grace = 2
	session.hitCount = 0

	local excaliburEffect = session.jan:Add(
		ReplicatedStorage.Assets.VFX.DiggingVFX.ExcaliburEffect:Clone()
	)
	excaliburEffect:PivotTo(session.groundCFrame)
	excaliburEffect.Parent = session.model

	-- Excalibur.SetPlayingExcalibur(true)
	local excaliburTrack = SoundService.Master.Music.Excalibur
	excaliburTrack.Looped = true
	excaliburTrack:Play()
	session.jan:Add(function()
		-- Excalibur.SetPlayingExcalibur(false)
		excaliburTrack:Stop()
	end)

	Animations.LoadAnimation(
		PullingExcalibur,
		Enum.AnimationPriority.Action,
		true,
		false
	)
	session.jan:Add(function()
		Animations.LoadAnimation(
			PullingExcalibur,
			Enum.AnimationPriority.Action,
			true,
			true
		)
		Animations.LoadAnimation(
			FinalPullExcalibur,
			Enum.AnimationPriority.Action,
			false,
			false
		)
	end)

	return session
end

local rng = Random.new()

local function spawnNotification(
	session,
	text: string,
	textColor: Color3,
	options: {
		animateEntrance: boolean?,
		lifetime: number?,
	}
)
	options = options or {}
	options = {
		animateEntrance = options.animateEntrance or false,
		lifetime = options.lifetime or 1,
	}

	local perfectTemplate = ReplicatedStorage.Assets.UI.Perfect
	if not perfectTemplate then return end

	local notification = perfectTemplate.TextLabel:Clone() :: TextLabel
	if session.lastNotif then session.lastNotif:Destroy() end
	session.lastNotif = notification

	-- Set text and styling
	notification.Text = text
	notification.TextColor3 = textColor
	notification.Rotation = rng:NextInteger(-30, 30)

	-- Attach safely to billboard or character head
	notification.Parent = session.ui
	notification.Position = UDim2.fromScale(rng:NextNumber(), rng:NextNumber())

	-- Auto-destroy after some time (default 1 sec)
	task.delay(options.lifetime, function()
		if notification and notification.Parent then notification:Destroy() end
	end)

	return notification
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

ExcaliburMinigame.onClick = function(session)
	session.progress:set(Fusion.peek(session.progress) + 6)
	session.hitCount += 1
	spawnNotification(
		session,
		`x{session.hitCount} taps!`,
		Color3.fromRGB(250, 255, 97)
	)
	CameraController:AddShake(0.6, 1.0, 0.3)
	pulseEffect(session.scope, Color3.fromRGB(250, 255, 97))
	if Fusion.peek(session.progress) >= 100 then
		ExcaliburMinigame.Success(session)
		return
	end
end

local PROGRESS_DRAIN_RATE = 20
ExcaliburMinigame.Update = function(session, dt)
	if session.grace > 0 then
		session.grace -= dt
		return
	end

	session.progress:set(
		math.clamp(
			Fusion.peek(session.progress) - dt * PROGRESS_DRAIN_RATE,
			0,
			100
		)
	)
	if Fusion.peek(session.progress) <= 0 then
		ExcaliburMinigame.Failure(session)
		return
	end

	-- updateUI(session, dt)
end

local autoDigEnabled = scope:Value(false)
local autoDig = useAttribute(scope, player, "AutoDig")
local permAutoDig = useAttribute(scope, player, "PermanentAutoDig")

local autoDigAvailable = scope:Computed(function(use)
	local _autoDig = use(autoDig)
	return use(permAutoDig) ~= nil or (_autoDig and _autoDig > 0)
end)

ExcaliburMinigame.Success = function(session)
	if Fusion.peek(autoDigAvailable) and Fusion.peek(autoDigEnabled) then
		local EndDigRF = Net:RemoteFunction("EndDig")
		EndDigRF:InvokeServer(true)
	else
		local EndDigRE = Net:RemoteEvent("EndDig")
		EndDigRE:FireServer(true)
	end

	session.Digging.setCooldown(1)
	session.jan:Cleanup()

	if Fusion.peek(autoDigAvailable) and Fusion.peek(autoDigEnabled) then
		task.wait(0.05)
		session.Digging.startNewSession(true)
	end
end

ExcaliburMinigame.Failure = function(session)
	local digFailedRE = Net:RemoteEvent("DigFailed")
	digFailedRE:FireServer()

	session.Digging.setCooldown(1)
	session.jan:Cleanup()
end

return ExcaliburMinigame
