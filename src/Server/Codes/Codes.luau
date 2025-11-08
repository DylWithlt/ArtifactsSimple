local ServerScriptService = game:GetService("ServerScriptService")

local GrantPotion = require(ServerScriptService.Server.Potions.GrantPotion)
local Codes = {}

Codes.Data = {
	{
		Code = "December",
		claim = function(player)
			GrantPotion(player, "AutoDig", 15 * 60)
		end,
	},
}

Codes.lut = {}
for _, v in Codes.Data do
	Codes.lut[v.Code:lower()] = v
end

return Codes
