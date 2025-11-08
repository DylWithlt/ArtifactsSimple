local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AutoSellChangedSignal =
	require(ServerScriptService.Server.AutoSell.Signals.AutoSellChangedSignal)
local AutoSellComponent =
	require(ServerScriptService.Server.Player.Components.AutoSellComponent)
local Net = require(ReplicatedStorage.Packages.Net)

local UpdateAutoSellRaritySettingRE =
	Net:RemoteEvent("UpdateAutoSellRaritySetting")

UpdateAutoSellRaritySettingRE.OnServerEvent:Connect(
	function(player, rarityToggle, set: boolean)
		local autoSell = AutoSellComponent.get(player)
		if not autoSell then return end

		autoSell.enabledRarities[rarityToggle] = if set then set else nil
		AutoSellChangedSignal:Fire(player)
	end
)

local UpdateAutoSellThreshSettingRE =
	Net:RemoteEvent("UpdateAutoSellThreshSetting")
UpdateAutoSellThreshSettingRE.OnServerEvent:Connect(function(player, num)
	local autoSell = AutoSellComponent.get(player)
	if not autoSell then return end
	if typeof(num) ~= "number" then return end

	autoSell.minValue = math.round(num)
	AutoSellChangedSignal:Fire(player)
end)
