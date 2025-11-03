local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local DiggingMinigame = require(
	StarterPlayer.StarterPlayerScripts.Client.Digging.minigames.DiggingMinigame
)
local Net = require(ReplicatedStorage.Packages.Net)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local ToolFactory =
	require(StarterPlayer.StarterPlayerScripts.Client.ToolFactory)

local player = Players.LocalPlayer

local minigameModule = nil
local activeSession = nil

local cooldown = 0
local function setCooldown(t)
	cooldown = os.clock() + t
end

local function loadNext(newModule)
	minigameModule = newModule
	activeSession = newModule.Start(activeSession)
end

local function canUse()
	if os.clock() < cooldown then
		PlaySFX("Error")
		return false
	end

	return true
end

local BeginDigRF = Net:RemoteFunction("BeginDig")

local function startNewSession()
	if activeSession then activeSession.jan:Destroy() end
	local data: { artifactInfo: {}, shovelInfo: {} } = BeginDigRF:InvokeServer()
	if not data then
		warn("excavate returned nothing.")
		return
	end

	minigameModule = DiggingMinigame
	activeSession = DiggingMinigame.Start(
		data.artifactInfo,
		data.equippedShovel,
		data.cframe,
		{
			setCooldown = setCooldown,
			loadNext = loadNext,
		}
	)
	if not activeSession then
		minigameModule = nil

		warn("failed to start dig session")
		return
	end
	activeSession.jan:Add(function()
		activeSession = nil
		minigameModule = nil
	end)
end

ToolFactory {
	activated = function()
		if not canUse() then return end

		if not activeSession then
			startNewSession()
			return
		end
		if not minigameModule then return end
		if not activeSession then return end

		minigameModule.onClick(activeSession)
	end,
	filter = function(tool)
		return tool:HasTag("DiggingTool")
	end,
	equipped = function(tool, jan)
		print("activated shovel")
		if activeSession then activeSession.jan:Cleanup() end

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
		if activeSession then activeSession.jan:Destroy() end
	end,
}
