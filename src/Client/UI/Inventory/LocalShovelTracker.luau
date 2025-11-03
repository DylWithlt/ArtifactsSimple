local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local player = Players.LocalPlayer

local scope = Fusion.scoped(Fusion)

player.PlayerGui:WaitForChild("UI") -- if you remove this it stops working...

local shovel = scope:Value(nil)
-- scope:Observer(shovel):onBind(function()
-- 	print("shovel", Fusion.peek(shovel))
-- end)

task.spawn(function()
	player.Backpack.ChildAdded:Connect(function(inst)
		-- print("inst adedd")
		if inst:HasTag("DiggingTool") then shovel:set(inst) end
	end)
	for _, v: Instance in player.Backpack:GetChildren() do
		-- print("inst in backpack", v)
		if v:HasTag("DiggingTool") then
			-- print("found shovel in backpack")
			shovel:set(v)
		end
	end
end)

return shovel
