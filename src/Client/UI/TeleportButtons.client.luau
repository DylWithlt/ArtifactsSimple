local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

local teleportButtons = ui.HUD.TeleportButtons

local scope = Fusion.scoped(Fusion)

scope:Hydrate(teleportButtons.Home) {
	[Fusion.OnEvent("Activated")] = function()
		PlaySFX("UI click")
		local plot = PlotInfo.plot
		if not plot then return end
		local _spawn = plot:FindFirstChild("Spawn")
		if not _spawn then return end

		local character = player.Character
		if not character then return end

		character:PivotTo(_spawn:GetPivot())
	end,
	[Fusion.OnEvent("MouseEnter")] = function()
		PlaySFX("HoverUI")
	end,
}
scope:Hydrate(teleportButtons.Mine) {
	[Fusion.OnEvent("Activated")] = function()
		PlaySFX("UI click")

		local teleportPoint =
			workspace.TeleportPoints:FindFirstChild("ShopTeleportPoint")
		if not teleportPoint then return end

		local character = player.Character
		if not character then return end

		character:PivotTo(teleportPoint:GetPivot())
	end,
	[Fusion.OnEvent("MouseEnter")] = function()
		PlaySFX("HoverUI")
	end,
}
