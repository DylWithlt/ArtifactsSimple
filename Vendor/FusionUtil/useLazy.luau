local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

-- rate: seconds to wait between each batch
-- batchSize: number of elements per batch
local function useLazy(scope, fusionVal, rate: number, batchSize: number)
	-- Input validation
	assert(rate > 0, "Rate must be positive")
	assert(
		batchSize > 0 and batchSize == math.floor(batchSize),
		"Batch size must be a positive integer"
	)

	local ret = scope:Value {}
	local itemDict = {} -- Current state tracking
	local isProcessing = false
	local pendingSnapshot = nil -- Store the most recent snapshot to process
	local hasNewData = false -- Flag to indicate new data arrived during processing
	local processConnection
	local lastProcessTime = 0 -- Debounce mechanism

	-- Helper function to create array from dictionary
	local function createArrayFromDict()
		local array = {}
		for instance in pairs(itemDict) do
			table.insert(array, instance)
		end
		return array
	end

	-- Helper function to deduplicate array
	local function deduplicateArray(arr)
		if not arr or #arr == 0 then return {} end

		local deduped = {}
		local seen = {}
		for _, instance in ipairs(arr) do
			if instance and not seen[instance] then
				seen[instance] = true
				table.insert(deduped, instance)
			end
		end
		return deduped
	end

	-- Helper function to process items in batches with yield safety
	local function processBatch(items, isAddition, batchName)
		if #items == 0 then return end

		local index = 1
		while index <= #items do
			-- Check if new data arrived during processing
			if hasNewData then
				-- Don't abandon current batch, but note that we need to reprocess
				break
			end

			local endIndex = math.min(index + batchSize - 1, #items)

			-- Process current batch
			for i = index, endIndex do
				local instance = items[i]
				if isAddition then
					itemDict[instance] = true
				else
					itemDict[instance] = nil
				end
			end

			-- Update Fusion value
			ret:set(createArrayFromDict())

			index = endIndex + 1

			-- Wait only if there are more batches to process and no new data
			if index <= #items and not hasNewData then task.wait(rate) end
		end
	end

	-- Enhanced queue processing with better handling of updates during processing
	local function processQueue()
		if isProcessing then
			hasNewData = true -- Signal that new data arrived
			return
		end

		isProcessing = true

		-- Process until no new data arrives
		while pendingSnapshot or hasNewData do
			hasNewData = false

			-- Get the current snapshot to process
			local currentSnapshot = pendingSnapshot
			pendingSnapshot = nil

			if not currentSnapshot then
				-- Re-fetch if we don't have a pending snapshot
				currentSnapshot = Fusion.peek(fusionVal)
			end

			-- Handle nil/empty snapshots gracefully
			if not currentSnapshot or type(currentSnapshot) ~= "table" then
				currentSnapshot = {}
			end

			-- Deduplicate the snapshot
			local snapshot = deduplicateArray(currentSnapshot)

			-- Convert snapshot to set for O(1) lookup
			local newInstancesSet = {}
			for _, instance in ipairs(snapshot) do
				newInstancesSet[instance] = true
			end

			-- Identify instances to remove
			local toRemove = {}
			for instance in pairs(itemDict) do
				if not newInstancesSet[instance] then
					table.insert(toRemove, instance)
				end
			end

			-- Identify instances to add
			local toAdd = {}
			for instance in pairs(newInstancesSet) do
				if not itemDict[instance] then table.insert(toAdd, instance) end
			end

			-- Process removals first
			if #toRemove > 0 then processBatch(toRemove, false, "removals") end

			-- Process additions
			if #toAdd > 0 then processBatch(toAdd, true, "additions") end

			-- Small yield to prevent infinite loops and allow other code to run
			task.wait()
		end

		isProcessing = false
		lastProcessTime = tick()
	end

	-- Enhanced observer with debouncing and better update handling
	processConnection = scope:Observer(fusionVal):onBind(function()
		local snapshot = Fusion.peek(fusionVal)

		-- Handle nil/empty snapshots gracefully
		if not snapshot or type(snapshot) ~= "table" then snapshot = {} end

		-- Store the latest snapshot (this ensures we always process the most recent data)
		pendingSnapshot = snapshot
		hasNewData = true

		-- Debounce rapid updates (prevents spam from laggy connections)
		local currentTime = tick()
		if currentTime - lastProcessTime < rate / 4 then -- Quarter of the batch rate
			-- If we're getting updates too rapidly, delay processing slightly
			task.wait(rate / 4)
		end

		-- Spawn processing if not already running
		if not isProcessing then task.spawn(processQueue) end
	end)

	-- Enhanced cleanup method
	ret.cleanup = function()
		if processConnection then
			processConnection:disconnect()
			processConnection = nil
		end
		itemDict = {}
		pendingSnapshot = nil
		hasNewData = false
		isProcessing = false
	end

	-- Add debug method for troubleshooting
	ret.getDebugInfo = function()
		return {
			isProcessing = isProcessing,
			hasNewData = hasNewData,
			pendingSnapshot = pendingSnapshot and #pendingSnapshot or 0,
			currentItems = createArrayFromDict(),
			itemCount = 0,
		}
	end

	-- Initialize with current value
	local initialSnapshot = Fusion.peek(fusionVal)
	if
		initialSnapshot
		and type(initialSnapshot) == "table"
		and #initialSnapshot > 0
	then
		pendingSnapshot = initialSnapshot
		hasNewData = true
		task.spawn(processQueue)
	end

	return ret
end

return useLazy
