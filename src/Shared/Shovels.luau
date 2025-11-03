local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- ReplicatedStorage/Data/Shovels.lua
local Shovels = {}

--For robux you could manually set it OR get the price of the gamepass. Manual is safer

Shovels.Enchantements = {
	["Strong"] = {
		Power = 0,
		Luck = 0,
		Damage = 10,
		Chance = 20,
		Description = "+10% more Damage. Decreases time to dig by reducing artifact chance by 10%.",
		Color = Color3.fromRGB(199, 41, 41),
	},
	["Lucky"] = {
		Power = 0,
		Luck = 20,
		Damage = 0,
		Chance = 20,
		Description = "Increases Luck by +15%, giving higher chances for rarer items.",
		Color = Color3.fromRGB(87, 232, 65),
	},
	["Powerful"] = {
		Power = 10,
		Luck = 0,
		Damage = 0,
		Chance = 20,
		Description = "+10% more Power. Makes the minigame bar bigger for easier digging.",
		Color = Color3.fromRGB(159, 80, 255),
	},
	["Iridescent"] = {
		Power = 7.5,
		Luck = 7.5,
		Damage = 7.5,
		Chance = 12,
		LuckyChance = 35,
		Description = "+7.5% increase to all stats (Luck, Power, Damage).",
		Color = Color3.fromRGB(246, 156, 237),
	},
	["Confident"] = {
		Power = -35,
		Luck = 0,
		Damage = 25,
		Chance = 8,
		LuckyChance = 25,
		Description = "Reduces Power by -35% but increases Damage by +25%. Smaller bar but hits harder.",
		Color = Color3.fromRGB(255, 117, 117),
	},
	["Unlucky"] = {
		Power = 20,
		Luck = -30,
		Damage = 20,
		Chance = 8,
		LuckyChance = 18,
		Description = "Reduces Luck by -30% but increases Power & Damage by +20%. Easier to use but worse loot.",
		Color = Color3.fromRGB(181, 82, 43),
	},
	["Sluggish"] = {
		Power = -30,
		Luck = 30,
		Damage = -30,
		Chance = 7,
		LuckyChance = 12,
		Description = "Reduces Power & Damage by -30% but increases Luck by +25%. Slower digging but better items.",
		Color = Color3.fromRGB(140, 110, 216),
	},
	["Modified"] = {
		Power = -5,
		Luck = -5,
		Damage = -5,
		Chance = 5,
		LuckyChance = 10,
		Description = "Reduces all stats by -5% but increases chance for Modified Items by +50% (more valuable).",
		Color = Color3.fromRGB(255, 255, 255), -- ColorSequence.new(Color3.fromRGB(150, 185, 241), Color3.fromRGB(255, 255, 255)),
	},
}

Shovels.Data = {
	["Wooden"] = {
		ID = "Wooden",
		Name = "Wooden Shovel",
		ImageID = "rbxassetid://138449935698885",
		Price = 0,
		Robux = 50,
		DevProduct = 138449935698885,

		Luck = 5,
		Power = 18,
		Damage = 12,

		Rarity = "Common",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(181, 115, 0),
		GlowClor = Color3.fromRGB(122, 81, 0),
		LeftColor = Color3.fromRGB(67, 47, 0),
		Order = 1,
	},
	["Primal"] = {
		ID = "Primal",
		Name = "Primal Shovel",
		ImageID = "rbxassetid://72657648318170",
		Price = 7500,
		Robux = 50,
		DevProduct = 130870479678766,

		Luck = 10,
		Power = 18,
		Damage = 16,

		Rarity = "Common",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(189, 195, 199),
		GlowClor = Color3.fromRGB(153, 153, 153),
		LeftColor = Color3.fromRGB(71, 71, 71),
		Order = 2,
	},
	["Steel"] = {
		ID = "Steel",
		Name = "Steel Shovel",
		ImageID = "rbxassetid://114042875213034",
		Price = 25000,
		Robux = 0,
		DevProduct = 0,

		Luck = 15,
		Power = 22,
		Damage = 17,

		Rarity = "Uncommon",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(89, 95, 112),
		GlowClor = Color3.fromRGB(109, 109, 109),
		LeftColor = Color3.fromRGB(211, 204, 204),
		Order = 3,
	},
	["Copper"] = {
		ID = "Copper",
		Name = "Copper Shovel",
		ImageID = "rbxassetid://93980795930939",
		Price = 75000,
		Robux = 0,
		DevProduct = 0,

		Luck = 20,
		Power = 23,
		Damage = 18,

		Rarity = "Epic",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(219, 118, 84),
		GlowClor = Color3.fromRGB(166, 77, 0),
		LeftColor = Color3.fromRGB(88, 56, 0),
		Order = 4,
	},
	["Gold"] = {
		ID = "Gold",
		Name = "Gold Shovel",
		ImageID = "rbxassetid://137014388208031",
		Price = 175000,
		Robux = 0,
		DevProduct = 0,

		Luck = 25,
		Power = 24,
		Damage = 21,

		Rarity = "Rare",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(255, 200, 0),
		GlowClor = Color3.fromRGB(154, 115, 0),
		LeftColor = Color3.fromRGB(85, 64, 0),
		Order = 5,
	},
	["Sapphire"] = {
		ID = "Sapphire",
		Name = "Sapphire Shovel",
		ImageID = "rbxassetid://91733959170699",
		Price = 400000,
		Robux = 0,
		DevProduct = 0,

		Luck = 30,
		Power = 27,
		Damage = 23,

		Rarity = "Epic",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(37, 76, 182),
		GlowClor = Color3.fromRGB(54, 92, 197),
		LeftColor = Color3.fromRGB(29, 44, 85),
		Order = 6,
	},
	["Diamond"] = {
		ID = "Diamond",
		Name = "Diamond Shovel",
		ImageID = "rbxassetid://128566098433662",
		Price = 1000000,
		Robux = 0,
		DevProduct = 0,

		Luck = 36,
		Power = 27,
		Damage = 25,

		Rarity = "Legendary",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(53, 238, 241),
		GlowClor = Color3.fromRGB(61, 177, 179),
		LeftColor = Color3.fromRGB(25, 64, 67),
		Order = 7,
	},
	["Obsidian"] = {
		ID = "Obsidian",
		Name = "Obsidian Shovel",
		ImageID = "rbxassetid://110377180363616",
		Price = 2300000,
		Robux = 0,
		DevProduct = 0,

		Luck = 42,
		Power = 31,
		Damage = 28,

		Rarity = "Mythic",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(119, 49, 240),
		GlowClor = Color3.fromRGB(104, 34, 165),
		LeftColor = Color3.fromRGB(65, 25, 100),
		Order = 8,
	},
	["Crystal"] = {
		ID = "Crystal",
		Name = "Crystal Shovel",
		ImageID = "rbxassetid://124349866170631",
		Price = 5_000_000,
		Robux = 0,
		DevProduct = 0,

		Luck = 50,
		Power = 35,
		Damage = 31,

		Rarity = "Mythic",
		DigPower = 1,
		BaseValue = 50,
		Description = "Temporary description text.",
		BackgroundColor = Color3.fromRGB(45, 162, 240),
		GlowClor = Color3.fromRGB(30, 106, 165),
		LeftColor = Color3.fromRGB(28, 59, 100),
		Order = 9,
	},
}

function Shovels:GetTool(shovelName)
	return ReplicatedStorage.Assets.Tools.Shovels:FindFirstChild(
		shovelName .. "Shovel"
	)
end

function Shovels:GetShovelEffect(shovel_tool: Tool)
	local baseInfo = Shovels.Data[shovel_tool:GetAttribute("Type")]
	local enchant = shovel_tool:GetAttribute("Enchant")
	local info = {
		Damage = baseInfo.Damage,
		Luck = baseInfo.Luck,
		Power = baseInfo.Power,
	}
	if enchant and Shovels.Enchantements[enchant] then
		info.Damage *= 1 + Shovels.Enchantements[enchant].Damage / 100
		info.Luck *= 1 + Shovels.Enchantements[enchant].Luck / 100
		info.Power *= 1 + Shovels.Enchantements[enchant].Power / 100
	end

	return info
end

return Shovels
