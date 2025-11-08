local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DiscordComponent =
	require(ServerScriptService.Server.Player.Components.DiscordComponent)
local FormatDHMS = require(ReplicatedStorage.Shared.Modules.FormatDHMS)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Net = require(ReplicatedStorage.Packages.Net)
local RoVer = require(ServerScriptService.Server.Discord.RoVer)

local GUILD_ID = "1406332328527007846"

local perPlayerRateLimit = {}

local function IsInDiscord(player: Player): (boolean, string?)
	local discord = DiscordComponent.get(player)
	if not discord then return false, "No Profile" end
	if discord.verified then return false, "Already verified." end

	if
		discord.Data.NextVerifyCheckTime
		and discord.Data.NextVerifyCheckTime > DateTime.now().UnixTimestamp
	then
		return false,
			`Rate limited; wait {FormatDHMS(
				discord.Data.NextVerifyCheckTime - DateTime.now().UnixTimestamp
			)}`
	end
	discord.Data.NextVerifyCheckTime = DateTime.now().UnixTimestamp + 5 * 60

	local inGuild, discordUsers, err =
		RoVer.IsRobloxInGuildAsync(GUILD_ID, player.UserId)
	if not inGuild then
		return false, "Not in Server. Try again in 5 minutes."
	end

	discord.Data.DiscordVerified = true

	GrantGold(player, 10_000)
	AnalyticsService:LogEconomyEvent(
		player,
		Enum.AnalyticsEconomyFlowType.Sink,
		"Gold",
		10_000,
		discord.Data.Gold,
		Enum.AnalyticsEconomyTransactionType.Onboarding.Name,
		"Discord"
	)

	return true, "Success"
end

-- Players.PlayerAdded:Once(function(player)
-- 	print("RoVer", IsInDiscord(player))
-- end)

Players.PlayerRemoving:Connect(function(player)
	perPlayerRateLimit[player.UserId] = nil
end)

local CheckDiscordVerifyRF = Net:RemoteFunction("CheckDiscordVerify")

function CheckDiscordVerifyRF.OnServerInvoke(player)
	return IsInDiscord(player)
end
