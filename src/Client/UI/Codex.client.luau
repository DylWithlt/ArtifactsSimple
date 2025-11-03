local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local scope = Fusion.scoped(Fusion)

local player = Players.LocalPlayer

local ui = player.PlayerGui:WaitForChild("UI")

-- scope:Hydrate(ui.Pages)
