local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local Passes = require(ReplicatedStorage.Shared.Passes)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)

return function(registry)
	registry:RegisterType(
		"gamepass",
		registry.Cmdr.Util.MakeEnumType("Gamepass", getKeys(Passes.FromName))
	)
end
