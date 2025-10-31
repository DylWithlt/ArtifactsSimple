local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Artifacts)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)

return function(registry)
	registry:RegisterType(
		"artifact",
		registry.Cmdr.Util.MakeEnumType("Artifact", getKeys(Artifacts.Data))
	)
end
