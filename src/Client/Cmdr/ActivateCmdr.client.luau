local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Packages.Net)
local Promise = require(ReplicatedStorage.Packages.Promise)

Promise.try(function()
	return ReplicatedStorage:WaitForChild("CmdrClient")
end)
	:andThen(function(cmdrClient)
		local Cmdr = require(cmdrClient) :: any
		Cmdr:SetActivationKeys { nil }

		return Promise.delay(1):andThen(function()
			return Cmdr
		end)
	end)
	:andThen(function(Cmdr)
		Promise.try(function()
			return game:GetService("MarketplaceService")
				:GetProductInfo(game.PlaceId)
		end)
			:andThen(function(placeInfo)
				Cmdr:SetPlaceName(placeInfo.Name)
			end)
			:catch(warn)

		Promise.try(function()
			local IsAdminRF: RemoteFunction = Net:RemoteFunction("IsAdmin")
			return IsAdminRF:InvokeServer()
		end)
			:andThen(function(isAdmin)
				if isAdmin then Cmdr:SetActivationKeys { Enum.KeyCode.F2 } end
			end)
			:catch(warn)
	end)
	:catch(warn)
