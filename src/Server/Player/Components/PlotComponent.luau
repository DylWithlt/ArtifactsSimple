local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InjectLifecycleSignals =
	require(ServerScriptService.Server.InjectLifecycleSignals)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local World = require(ServerScriptService.Server.World)

local PlotComponent = {}

function PlotComponent:add(player, plotModel)
	local comp = {}

	comp.jan = Janitor.new()
	comp.plotBaseModel = plotModel
	plotModel:SetAttribute("Owner", player.UserId)
	comp.jan:Add(function()
		plotModel:SetAttribute("Owner", nil)
	end)
	comp.plotSpots = {}

	return comp
end

function PlotComponent:removed(player, comp: unknown)
	comp.jan:Destroy()
end

return World.factory(InjectLifecycleSignals(PlotComponent))
