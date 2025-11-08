local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Products = require(ReplicatedStorage.Shared.Products.Products)

local AddLuck = require(ServerScriptService.Server.ServerLuck.AddLuck)
local ProductProcessorRegistry =
	require(ServerScriptService.Server.MONETIZATION.ProductProcessorRegistry)

ProductProcessorRegistry.register(
	`{Products.fromName.ServerLuck1.ProductId}`,
	function(player)
		AddLuck(1, 15 * 60)
		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.ServerLuck2.ProductId}`,
	function(player)
		AddLuck(2, 15 * 60)
		return true
	end
)
ProductProcessorRegistry.register(
	`{Products.fromName.ServerLuck3.ProductId}`,
	function(player)
		AddLuck(3, 30 * 60)
		return true
	end
)

return 0
