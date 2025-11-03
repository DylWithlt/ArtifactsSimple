local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Animations = require(StarterPlayer.StarterPlayerScripts.Client.Animations)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Net = require(ReplicatedStorage.Packages.Net)
local PlotInfo =
	require(StarterPlayer.StarterPlayerScripts.Client.Plot.PlotInfo)
local ToolFactory =
	require(StarterPlayer.StarterPlayerScripts.Client.ToolFactory)
local debounce = require(ReplicatedStorage.Vendor.FnUtil.debounce)
local DrinkPotionRE = Net:RemoteEvent("DrinkPotion")

ToolFactory {
	activated = debounce(function(tool, jan)
		-- potion tool
		Animations.LoadAnimation(
			ReplicatedStorage.Assets.Animations.Drink,
			Enum.AnimationPriority.Action,
			false,
			false
		)

		task.wait(0.6)
		DrinkPotionRE:FireServer(tool:GetAttribute("ID"))
		task.wait(0.5)
	end),
	filter = function(tool)
		return tool:HasTag("PotionTool")
	end,
	equipped = function(tool, jan) end,
	unequipped = function(tool, jan)
		jan:Cleanup()
	end,
}
