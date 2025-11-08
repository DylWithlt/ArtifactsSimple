local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ArtifactGen = require(ReplicatedStorage.Shared.Artifacts.ArtifactGen)
local Buffs = require(ReplicatedStorage.Shared.Buffs)
local getKeys = require(ReplicatedStorage.Vendor.TableUtil.getKeys)
local weightedRandom = require(ReplicatedStorage.Vendor.weightedRandom)
local MAX_INT = 2147483647 -- safe cap for Random.new input

local function getTimeSeed()
	return DateTime.now().UnixTimestamp // (24 * 60 * 60) -- days since epoch
end

-- mix seed + index into a stable per-index seed (keeps it in integer range)
local function mixSeed(daySeed, i)
	-- a simple linear-mix with a large prime - avoids trivial collisions/patterns
	local v = (daySeed * 1000003 + i) % MAX_INT
	if v == 0 then v = 1 end
	return v
end

local function getInfPassNthReward(i)
	assert(i >= 1, "i must be >= 1")
	local daySeed = getTimeSeed()
	local perSeed = mixSeed(daySeed, i)
	local rng = Random.new(perSeed)

	local rewardType = weightedRandom(
		{ "Gold", "Buff", "Artifact" },
		{ 1, 0.5, 0.1 },
		rng
	)
	if rewardType == "Artifact" then
		local artifactInfo = ArtifactGen.GenerateArtifact {
			RNG = Random.new(perSeed),
			luckModifiers = {
				ArtifactGen.CreateLuckModifier("fixed", 10 + 5 * i),
			},
		}
		return {
			Type = "Artifact",
			meta = artifactInfo,
		}
	elseif rewardType == "Buff" then
		local opts = getKeys(Buffs.Data)
		local chosenBuff = opts[rng:NextInteger(1, #opts)]
		return {
			Type = "Buff",
			Buff = chosenBuff,
		}
	else
		local BASE_GOLD = 100
		local reward = {
			Type = "Gold",
			Amount = BASE_GOLD * (1 + (0.2 * i)),
		}
		return reward
	end
end

return getInfPassNthReward
