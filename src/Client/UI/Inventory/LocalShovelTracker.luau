local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local player = Players.LocalPlayer

local scope = Fusion.scoped(Fusion)

player.PlayerGui:WaitForChild("UI") -- if you remove this it stops working...

local shovel = scope:Value(nil)
scope:Observer(shovel):onBind(function()
	print("shovel", Fusion.peek(shovel))
end)

local function upd()
	for _, v: Instance in player.Backpack:GetChildren() do
		-- print("inst in backpack", v)
		if v:HasTag("DiggingTool") then
			-- print("found shovel in backpack")
			shovel:set(v)
		end
	end

	if player.Character then
		local _shovel = player.Character:FindFirstChildWhichIsA("Tool")
		if _shovel and _shovel:HasTag("DiggingTool") then
			shovel:set(_shovel)
		end
	end
end

task.spawn(function()
	local function trackBackpack()
		local backpack = player:FindFirstChild("Backpack")
		backpack.ChildAdded:Connect(upd)
		backpack.ChildRemoved:Connect(upd)
		upd()
	end
	player.ChildAdded:Connect(trackBackpack)
	trackBackpack()
	upd()
end)

return shovel
