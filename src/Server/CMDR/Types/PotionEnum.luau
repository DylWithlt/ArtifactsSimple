local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Potions = require(ReplicatedStorage.Shared.Potions)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)

return function(registry)
	registry:RegisterType(
		"potion",
		registry.Cmdr.Util.MakeEnumType("Potion", getKeys(Potions.Lut))
	)
end
