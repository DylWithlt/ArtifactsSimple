local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionTrack = require(ReplicatedStorage.Vendor.CollectionTrack)

-- simple name cache
local nameCache = {}

-- Backoff / budget config
local MAX_RETRIES = 6
local BASE_DELAY = 0.5 -- seconds (doubles each retry)
local MAX_DELAY = 8 -- max backoff seconds
local JITTER = 0.25 -- additive jitter up to this many seconds

-- Helper: random jitter
local function jitter()
	return math.random() * JITTER
end

-- Helper: wait until datastore budget for given request type is >= 1
local function waitForBudget(requestType)
	-- Defensive: if GetRequestBudgetForRequestType is missing for that enum, return immediately.
	-- (Roblox has historically changed/enhanced the enum; handle gracefully.)
	if not DataStoreService.GetRequestBudgetForRequestType then return end

	local ok, budget = pcall(function()
		return DataStoreService:GetRequestBudgetForRequestType(requestType)
	end)

	-- if we couldn't query budget, don't block forever — just return and let the call be retried by caller
	if not ok or type(budget) ~= "number" then return end

	-- loop until we have at least one request available
	while budget < 1 do
		task.wait(0.5 + jitter())
		ok, budget = pcall(function()
			return DataStoreService:GetRequestBudgetForRequestType(requestType)
		end)
		if not ok or type(budget) ~= "number" then
			-- can't determine budget; stop waiting here to avoid infinite loop
			return
		end
	end
end

-- Generic retry with exponential backoff and jitter
local function withRetries(fn, requestType)
	-- requestType is optional Enum.DataStoreRequestType to check budget
	local delay = BASE_DELAY
	for attempt = 1, MAX_RETRIES do
		-- if a requestType provided, wait for budget before attempting
		if requestType then waitForBudget(requestType) end

		local ok, result = pcall(fn)

		if ok then return true, result end

		-- failed, decide whether to retry
		if attempt == MAX_RETRIES then
			return false, result -- return the last error
		end

		-- backoff with jitter
		task.wait(math.min(delay, MAX_DELAY) + jitter())
		delay = delay * 2
	end

	-- fallback (should not reach)
	return false, "max retries reached"
end

-- safe wrapper for Players:GetNameFromUserIdAsync with retries (this can fail for network reasons)
local function safeGetNameFromUserIdAsync(uid)
	if nameCache[uid] then return nameCache[uid] end

	local success, res = withRetries(function()
		-- Players:GetNameFromUserIdAsync doesn't consume DataStore budget; it can still fail due to API
		return Players:GetNameFromUserIdAsync(uid)
	end, nil)

	if success and res then
		nameCache[uid] = res
		return res
	end

	-- fallback to user id as string if we couldn't resolve name
	return tostring(uid)
end

local function getPlayerByUserId(uid)
	-- keep your existing fast path for in-server players
	if nameCache[uid] then return nameCache[uid] end

	local player = Players:GetPlayerByUserId(uid)
	if player then
		nameCache[uid] = player.Name
		return player.Name
	end

	-- use safe wrapper with retry
	return safeGetNameFromUserIdAsync(uid)
end

return function(tagName, dataStoreName, statUpdater, statFormatter)
	local orderedDatastore = DataStoreService:GetOrderedDataStore(tagName)

	local function safeGetSortedAsync(isAscending, pageSize)
		-- GetSortedAsync consumes the GetSortedAsync budget.
		-- Wrap it so we don't call it when budget is depleted and to retry on transient failures.
		local success, res = withRetries(function()
			-- Wait for budget just before the call as an extra precaution
			waitForBudget(Enum.DataStoreRequestType.GetSortedAsync)
			-- call actual API
			local pages = orderedDatastore:GetSortedAsync(isAscending, pageSize)
			return pages
		end, Enum.DataStoreRequestType.GetSortedAsync)

		if not success then
			warn(
				("GetSortedAsync failed for %s: %s"):format(
					tagName,
					tostring(res)
				)
			)
			return nil
		end

		return res
	end

	local function updBoard(scroll)
		for _, v in scroll:GetChildren() do
			if v:IsA("Frame") and v.Name ~= "Template" then v:Destroy() end
		end

		local isAscending = false
		local pageSize = 50
		local pages = safeGetSortedAsync(isAscending, pageSize)
		if not pages then
			-- can't get data, bail out gracefully
			return
		end

		local top50 = pages:GetCurrentPage()

		for rank, data in ipairs(top50) do
			local name = data.key
			local points = data.value

			local temp = scroll.Template:Clone()
			temp.Name = tostring(rank)
			temp.Visible = true
			temp.Box.PlayerPlacement.Text = tostring(rank)
			-- resolve player name safely (async-ish with task.spawn)
			task.spawn(function()
				temp.PlayerName.Text = ("@%s"):format(getPlayerByUserId(name))
			end)
			temp.Value.Text = statFormatter(points)
			temp.Parent = scroll
		end
	end

	CollectionTrack(tagName, function(inst)
		local scroll = inst.Leaderboard.ScrollingFrame

		local function upd()
			-- Instead of doing all statUpdater calls at once we iterate and attempt each
			for _, player in Players:GetPlayers() do
				-- We wrap statUpdater in a retry. We don't assume which DataStoreRequestType it will use,
				-- so we conservatively check UpdateAsync budget before calling it. If statUpdater only
				-- reads, that's fine — we still check UpdateAsync as a conservative guard.
				local ok, err = withRetries(function()
					-- If your statUpdater writes a lot, consider making it handle its own waiting for budget/UpdateAsync calls.
					statUpdater(player, orderedDatastore)
				end, Enum.DataStoreRequestType.UpdateAsync)

				if not ok then
					warn(
						("failed during player update for %s: %s"):format(
							player.Name or "unknown",
							tostring(err)
						)
					)
				end
			end

			local ok2, err2 = withRetries(function()
				updBoard(scroll)
			end, Enum.DataStoreRequestType.GetSortedAsync)

			if not ok2 then
				warn(("problem when updating board: %s"):format(tostring(err2)))
			end
		end

		-- background updater
		task.spawn(function()
			while task.wait(60) do
				upd()
			end
		end)
		-- initial update
		upd()
	end)
end
