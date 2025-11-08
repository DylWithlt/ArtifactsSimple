local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Janitor = require(ReplicatedStorage.Packages.Janitor)

local player = Players.LocalPlayer

return function(props: {
	filter: () -> (),
	equipped: (() -> ())?,
	activated: (() -> ())?,
	unequipped: (() -> ())?,
})
	local jan = Janitor.new()
	local tracked = {}
	local function equipped(tool)
		if props.equipped then props.equipped(tool, jan) end
	end

	local function registerTool(tool, character)
		if tracked[tool] then return end
		tracked[tool] = true
		tool.Equipped:Connect(function()
			print("equipped", tool)
			equipped(tool, jan)
		end)
		if tool.Parent == player.Character then equipped(tool, jan) end

		tool.Activated:Connect(function()
			if props.activated then props.activated(tool, jan) end
		end)

		tool.AncestryChanged:Connect(function(parent)
			if tool.Parent == player.Character then return end
			if props.unequipped then props.unequipped(tool, jan) end
			jan:Cleanup()
		end)
	end

	local function getDiggingTools()
		for _, v in player.Backpack:GetChildren() do
			if not v:IsA("Tool") then continue end
			if not props.filter(v) then continue end

			registerTool(v)
		end
	end

	local function trackBackpack()
		local backpack = player:FindFirstChild("Backpack")
		backpack.ChildAdded:Connect(getDiggingTools)
		getDiggingTools()
	end

	player.ChildAdded:Connect(trackBackpack)
	trackBackpack()
end
