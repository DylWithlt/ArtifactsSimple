local ReplicatedStorage = game:GetService("ReplicatedStorage")

local weldBetween = require(ReplicatedStorage.Vendor.weldBetween)

local Potions = {}

Potions.Data = {
	{
		Name = "Luck",
		ModelName = "LuckPotion",
		DisplayName = "x2 Luck Potion",
	},
	{
		Name = "GoldBoost",
		ModelName = "GoldBoostPotion",
		DisplayName = "x2 Gold Potion",
	},
	{
		Name = "FullAuto",
		ModelName = "FullAutoPotion",
		DisplayName = "Full Auto Potion",
	},
}

Potions.Lut = {}
for _, v in Potions.Data do
	Potions.Lut[v.Name] = v
end

function Potions:GetModel(potionName)
	local potionInfo = Potions.Lut[potionName]
	if not potionInfo then return end

	local model = ReplicatedStorage.Assets.Potions:FindFirstChild(
		potionInfo.ModelName,
		true
	)
	return model
end

local toolCache = {}
function Potions:GetTool(potionName)
	local cached = toolCache[potionName]
	if cached then return cached end

	local model = Potions:GetModel(potionName)
	if not model then return end

	local potionInfo = Potions.Lut[potionName]
	if not potionInfo then return end

	local tool = Instance.new("Tool")
	tool.Name = potionInfo.ModelName

	tool.RequiresHandle = true
	tool.CanBeDropped = false

	model = model:Clone()
	model.Parent = tool

	local handle = model:FindFirstChild("Handle")
		or model:FindFirstChild("Root")
	handle.Name = "Handle"
	handle.Parent = tool
	model.Parent = tool

	for _, v in tool:GetDescendants() do
		if not v:IsA("BasePart") then continue end
		v.Anchored = false
		v.CanCollide = false
		v.Massless = true

		if v == handle then continue end
		weldBetween(handle, v)
	end

	return tool
end

return Potions
