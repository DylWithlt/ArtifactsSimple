local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local DiggingMinigame = require(
	StarterPlayer.StarterPlayerScripts.Client.Digging.minigames.DiggingMinigame
)
local MinigameState =
	require(StarterPlayer.StarterPlayerScripts.Client.Digging.MinigameState)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer = require(
	StarterPlayer.StarterPlayerScripts.Client.UI.Notifications.NotifyPlayer
)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local ToolFactory =
	require(StarterPlayer.StarterPlayerScripts.Client.ToolFactory)

local player = Players.LocalPlayer

local minigameState = MinigameState

local cooldown = 0
local function setCooldown(t)
	cooldown = os.clock() + t
end

local function loadNext(newModule)
	minigameState.minigameModule = newModule
	minigameState.activeSession = newModule.Start(minigameState.activeSession)
end

local function canUse()
	if os.clock() < cooldown then
		PlaySFX("Error")
		NotifyPlayer {
			Message = `Not so fast!`,
		}
		return false
	end

	return true
end

local BeginDigRF = Net:RemoteFunction("BeginDig")

local function startNewSession(await)
	if minigameState.activeSession then
		minigameState.activeSession.jan:Destroy()
	end
	local data: { artifactInfo: {}, shovelInfo: {} } = BeginDigRF:InvokeServer()
	if not data then
		warn("excavate returned nothing.")
		return
	end

	minigameState.minigameModule = DiggingMinigame
	minigameState.activeSession = DiggingMinigame.Start(
		data.artifactInfo,
		data.equippedShovel,
		data.cframe,
		{
			setCooldown = setCooldown,
			loadNext = loadNext,
			startNewSession = startNewSession,
		}
	)
	if not minigameState.activeSession then
		minigameState.minigameModule = nil

		warn("failed to start dig session")
		return
	end
	minigameState.activeSession.jan:Add(function()
		minigameState.activeSession = nil
		minigameState.minigameModule = nil
	end)
end

ToolFactory {
	activated = function()
		if not canUse() then return end

		if not minigameState.activeSession then
			startNewSession()
			return
		end
		if not minigameState.minigameModule then return end
		if not minigameState.activeSession then return end

		minigameState.minigameModule.onClick(minigameState.activeSession)
	end,
	filter = function(tool)
		return tool:HasTag("DiggingTool")
	end,
	equipped = function(tool, jan)
		if minigameState.activeSession then
			minigameState.activeSession.jan:Cleanup()
		end

		local ToolMotor6DRF: RemoteEvent = Net:RemoteFunction("ToolMotor6D")
		ToolMotor6DRF:InvokeServer()

		Animations.LoadAnimation(
			ReplicatedStorage.Assets.Animations.ShovelIdle,
			Enum.AnimationPriority.Idle,
			true,
			false
		)
		jan:Add(function()
			Animations.StopLoadedAnimation(
				ReplicatedStorage.Assets.Animations.ShovelIdle
			)
		end)
	end,
	unequipped = function(tool, jan)
		-- print("unequipped")
		if minigameState.activeSession then
			minigameState.activeSession.jan:Destroy()
		end
		local EndDigRE = Net:RemoteEvent("EndDig")
		EndDigRE:FireServer(false)
	end,
}
