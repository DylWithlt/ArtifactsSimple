local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local PlaySFX = require(StarterPlayer.StarterPlayerScripts.Client.PlaySFX)

local scope = Fusion.scoped(Fusion)

local player = Players.LocalPlayer
local ui = player.PlayerGui:WaitForChild("UI")

for _, v in ui.HUD.PageButtons:GetChildren() do
	if not v:IsA("ImageButton") then continue end

	local isHover = scope:Value(false)
	scope:Hydrate(v) {
		[Fusion.OnEvent("MouseEnter")] = function()
			PlaySFX("HoverUI")

			isHover:set(true)
		end,
		[Fusion.OnEvent("MouseLeave")] = function()
			isHover:set(false)
		end,
		Size = scope:Spring(
			scope:Computed(function(use)
				return if use(isHover)
					then UDim2.fromScale(1.2, 1.2)
					else UDim2.fromScale(1, 1)
			end),
			25,
			0.5
		),
	}
end
