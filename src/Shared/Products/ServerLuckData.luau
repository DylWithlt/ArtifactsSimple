local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Products = require(ReplicatedStorage.Shared.Products.Products)

local ServerLuck = {}

function ServerLuck:GetLuckProduct(): number?
	local luckLevel = workspace:GetAttribute("LuckLevel")
	if not luckLevel then return Products.fromName.ServerLuck1.ProductId end

	if luckLevel == 0 then
		return Products.fromName.ServerLuck1.ProductId
	elseif luckLevel == 1 then
		return Products.fromName.ServerLuck2.ProductId
	elseif luckLevel == 2 then
		return Products.fromName.ServerLuck3.ProductId
	end

	return nil
end

return ServerLuck
