local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local DiggingMinigame = require(
	StarterPlayer.StarterPlayerScripts.Client.Digging.minigames.DiggingMinigame
)
local Net = require(ReplicatedStorage.Packages.Net)
local ToolFactory =
	require(StarterPlayer.StarterPlayerScripts.Client.ToolFactory)

local player = Players.LocalPlayer

local minigameModule = nil
local activeSession = nil

local function canUse()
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
		data.cframe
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
	equipped = function()
		print("activated shovel")
		if activeSession then activeSession.jan:Destroy() end
	end,
	unequipped = function()
		print("unequipped")
		if activeSession then activeSession.jan:Destroy() end
	end,
}
