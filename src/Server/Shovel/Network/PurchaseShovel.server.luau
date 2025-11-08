local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GoldComponent =
	require(ServerScriptService.Server.Player.Components.GoldComponent)
local GrantGold = require(ServerScriptService.Server.Gold.GrantGold)
local GrantShovel = require(ServerScriptService.Server.Shovel.GrantShovel)
local Net = require(ReplicatedStorage.Packages.Net)
local NotifyPlayer =
	require(ServerScriptService.Server.Notifications.NotifyPlayer)
local PlaySFXSignal = require(ServerScriptService.Server.SFX.PlaySFXSignal)
local ShovelComponent =
	require(ServerScriptService.Server.Player.Components.ShovelComponent)
local ShovelPurchased =
	require(ServerScriptService.Server.Shovel.Signals.ShovelPurchased)
local Shovels = require(ReplicatedStorage.Shared.Shovels)

local PurchaseShovelRE = Net:RemoteEvent("PurchaseShovel")

PurchaseShovelRE.OnServerEvent:Connect(function(player: Player, shovelId)
	local shovelComp = ShovelComponent.get(player)
	if not shovelComp then return end
	if shovelComp.Owned[shovelId] then
		shovelComp.Equipped = shovelId
		GrantShovel(player, shovelId)
		return
	end

	local shovelData = Shovels.Data[shovelId]
	if not shovelData then return end

	local price = shovelData.Price

	local goldComp = GoldComponent.get(player)
	if goldComp.Amount < price then
		NotifyPlayer:Fire(player, {
			Message = "You can't afford this shovel!",
		})
		PlaySFXSignal:Fire(player, "NotEnoughMoney")
		return
	end

	GrantGold(player, -price)
	GrantShovel(player, shovelId)

	PlaySFXSignal:Fire(player, "Purchase")

	ShovelPurchased:Fire(player, shovelId)
end)
