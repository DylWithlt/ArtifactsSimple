local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Packages.Net)
local RemoveItemFromInventory =
	require(ServerScriptService.Server.Inventory.RemoveItemFromInventory)

local RequestToolDeletionsRE: RemoteEvent =
	Net:RemoteEvent("RequestToolDeletions")

RequestToolDeletionsRE.OnServerEvent:Connect(
	function(player: Player, tools: { Tool })
		-- validate tool
		local validated = {}
		for _, v in tools do
			if
				v:IsA("Tool")
				and v.Parent == player.Backpack
				and not v:GetAttribute("Favorited")
			then
				table.insert(validated, v)
			end
		end

		for _, v in validated do
			local ID = v:GetAttribute("ID")
			RemoveItemFromInventory(player, ID)
		end
	end
)
