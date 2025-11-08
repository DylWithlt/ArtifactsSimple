local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Products = require(ReplicatedStorage.Shared.Products.Products)

local GrantSpin = require(ServerScriptService.Server.SpinWheel.GrantSpin)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.fromName.Spin.ProductId}`,
	function(player): boolean
		GrantSpin(player)
		return true
	end
)

return 0
