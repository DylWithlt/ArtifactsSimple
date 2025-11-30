local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local ProfileStore = require(ServerStorage.ServerPackages.ProfileStore)
local ProfileTemplate =
	require(ServerScriptService.Server.Player.ProfileTemplate)
local World = require(ServerScriptService.Server.World)

local ProfileComponent = {}

local PlayerStore =
	ProfileStore.New("PlayerStore-Dev3", ProfileTemplate.registry)

local function LoadProfile(player)
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Profile load fail - Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		player:Kick("Profile session end - Please rejoin.")
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	return profile
end

function ProfileComponent:add(player)
	local profile = LoadProfile(player)

	return profile
end

function ProfileComponent:removed(player, profile)
	-- print(profile.Data)
	profile:EndSession()
end

return World.factory(InjectLifecycleSignals(ProfileComponent))
