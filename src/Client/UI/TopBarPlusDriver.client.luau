local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local player = Players.LocalPlayer

local ActivePageValue =
	require(StarterPlayer.StarterPlayerScripts.Client.UI.ActivePageValue)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)

local Icon = TopBarPlus

local settingsIcon = Icon.new()
	:setName("Settings")
	:setImage("rbxassetid://73695440389574", "Selected")
	:setImage("rbxassetid://73695440389574", "Deselected")
	:setImageScale(0.8)
	:autoDeselect(true)
	:setCaption("Settings")
	:setOrder(-1)

settingsIcon.toggled:Connect(function(isSelected)
	ActivePageValue:set(
		Fusion.peek(ActivePageValue) ~= "Settings" and "Settings"
	)
end)
