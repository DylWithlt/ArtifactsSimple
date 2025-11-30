local GamePassService = game:GetService("GamePassService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GrantPass =
	require(ServerScriptService.Server.MONETIZATION.Gamepasses.GrantPass)
local Passes = require(ReplicatedStorage.Shared.Passes)
local PassesComponent =
	require(ServerScriptService.Server.Player.Components.PassesComponent)

PassesComponent.onAdded:Connect(function(player, comp)
	for k, _ in comp do
		GrantPass(player, k)
	end

	local data = Passes.Data
	for _, v in data do
		if
			MarketplaceService:UserOwnsGamePassAsync(player.UserId, v.passId)
		then
			comp[v.Name] = true
			GrantPass(player, v.Name)
		end
	end
end)
