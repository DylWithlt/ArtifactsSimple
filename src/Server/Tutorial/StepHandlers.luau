local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AdvanceTutorial =
	require(ServerScriptService.Server.Tutorial.AdvanceTutorial)
local ArtifactPlacedSignal =
	require(ServerScriptService.Server.Plot.Signals.ArtifactPlacedSignal)
local DugArtifact =
	require(ServerScriptService.Server.Digging.Signals.DugArtifact)
local GoldCollectedSignal =
	require(ServerScriptService.Server.Plot.Signals.GoldCollectedSignal)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local ShovelPurchased =
	require(ServerScriptService.Server.Shovel.Signals.ShovelPurchased)
local StepHandlers = {}

StepHandlers.Data = {
	{
		Step = 2,
		track = function(player)
			local jan = Janitor.new()
			jan:Add(
				DugArtifact:Connect(function(_player)
					if _player ~= player then return end

					AdvanceTutorial(player)
				end),
				"Disconnect"
			)

			return jan
		end,
	},
	{
		Step = 4,
		track = function(player)
			local jan = Janitor.new()
			jan:Add(
				ArtifactPlacedSignal:Connect(function(_player)
					if _player ~= player then return end

					AdvanceTutorial(player)
				end),
				"Disconnect"
			)

			return jan
		end,
	},
	{
		Step = 5,
		track = function(player)
			local jan = Janitor.new()
			jan:Add(
				GoldCollectedSignal:Connect(function(_player)
					if _player ~= player then return end

					AdvanceTutorial(player)
					NotifyPlayer:Fire(player, {
						Message = "Here's 10k gold for completing the tutorial!",
					})
					GrantGold(player, 10_000)
				end),
				"Disconnect"
			)

			return jan
		end,
	},
	{
		Step = 6,
		track = function(player)
			local jan = Janitor.new()
			jan:Add(
				ShovelPurchased:Connect(function(_player)
					if _player ~= player then return end

					AdvanceTutorial(player)
					NotifyPlayer:Fire(player, {
						Message = "Tutorial Completed!",
					})
					-- GrantGold(player, 10_000)
				end),
				"Disconnect"
			)

			return jan
		end,
	},
}

StepHandlers.lut = {}
for _, v in StepHandlers.Data do
	StepHandlers.lut[`{v.Step}`] = v
end

return StepHandlers
