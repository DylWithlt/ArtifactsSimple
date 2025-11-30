local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local GrantPass =
	require(ServerScriptService.Server.MONETIZATION.Gamepasses.GrantPass)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)

local Passes = require(ReplicatedStorage.Shared.Passes)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(
	function(player: Player, gamePassId, wasPurchased)
		if not wasPurchased then return end

		local passInfo = Passes.FromPassId[gamePassId]

		NotifyPlayer:Fire(player, {
			Message = `Purchased {passInfo.Name} Gamepass`,
		})

		if passInfo then GrantPass(player, passInfo.Name) end
	end
)
