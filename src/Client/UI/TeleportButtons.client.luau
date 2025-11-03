local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local FormatWithCommas =
	require(ReplicatedStorage.Shared.Modules.FormatWithCommas)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local teleportButtons = ui.HUD.TeleportButtons

local scope = Fusion.scoped(Fusion)

scope:Hydrate(teleportButtons.Home) {

	[Fusion.OnEvent("Activated")] = function()
		local plot = PlotInfo.plot
		if not plot then return end
		local _spawn = plot:FindFirstChild("Spawn")
		if not _spawn then return end

		local character = player.Character
		if not character then return end

		character:PivotTo(_spawn:GetPivot())
	end,
}
scope:Hydrate(teleportButtons.Mine) {

	[Fusion.OnEvent("Activated")] = function()
		local teleportPoint =
			workspace.TeleportPoints:FindFirstChild("MineTeleportPoint")
		if not teleportPoint then return end

		local character = player.Character
		if not character then return end

		character:PivotTo(teleportPoint:GetPivot())
	end,
}
