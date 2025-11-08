local ServerScriptService = game:GetService("ServerScriptService")

local InfinitePackComponent =
	require(ServerScriptService.Server.Player.Components.InfinitePackComponent)
local InfinitePackUpdated =
	require(ServerScriptService.Server.InfinitePack.Signals.InfinitePackUpdated)
return function(player)
	local infPack = InfinitePackComponent.get(player)
	if not infPack then
		print("no inf pack")
		return
	end
	local today = DateTime.now().UnixTimestamp // (24 * 60 * 60)
	if today ~= infPack.day then
		infPack.day = today
		infPack.index = 1
		print("resetting pack")
		InfinitePackUpdated:Fire(player)
		return
	end
end
