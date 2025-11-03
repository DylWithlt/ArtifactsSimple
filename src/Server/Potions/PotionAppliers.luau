local ServerScriptService = game:GetService("ServerScriptService")

local AddBuff = require(ServerScriptService.Server.Buffs.AddBuff)

local potionAppliers = {
	Luck = {
		Name = "Luck",
		apply = function(player, potionInfo)
			AddBuff(player, "Luck", potionInfo.durationInSeconds)
		end,
	},
	GoldBoost = {
		Name = "GoldBoost",
		apply = function(player, potionInfo)
			AddBuff(player, "GoldBoost", potionInfo.durationInSeconds)
		end,
	},
	FullAuto = {
		Name = "FullAuto",
		apply = function(player, potionInfo)
			AddBuff(player, "FullAuto", potionInfo.durationInSeconds)
		end,
	},
}

return potionAppliers
