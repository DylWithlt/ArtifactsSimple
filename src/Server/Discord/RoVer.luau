-- RoVerByRoblox (ModuleScript) - place in ServerScriptService
-- Usage:
-- local RoVer = require(ServerScriptService:WaitForChild("RoVerByRoblox"))
-- local inGuild, discordUsers, err = RoVer.IsRobloxInGuildAsync(guildId, playerOrRobloxId)

local HttpService = game:GetService("HttpService")
local module = {}

local API_BASE = "https://registry.rover.link/api"
local DEFAULT_CACHE_TTL = 24 * 60 * 60 -- 1 day default, change but must be <= 30 days per RoVer terms
local MAX_CACHE_TTL = 30 * 24 * 60 * 60 -- 30 days

-- Private config loader (server-only ModuleScript named "PrivateConfig" with ROVER_API_KEY)
local function getApiKey()
	return "rvr2g0aonb7crga4bq278r45blo4aodoqpyih8nrjck7ifbn7fn3wl55jdpe21yfu8e7"
end

-- Simple in-memory cache { ["guild:robloxId"] = { ts = os.time(), data = {inGuild, discordUsers, err} } }
local cache = {}

local function cleanupCache()
	local now = os.time()
	for k, v in pairs(cache) do
		local ttl = v.ttl or DEFAULT_CACHE_TTL
		if now - v.ts > ttl then cache[k] = nil end
	end
end

local function getHeaderValue(headers, name)
	if not headers then return nil end
	for k, v in pairs(headers) do
		if string.lower(k) == string.lower(name) then return v end
	end
	return nil
end

-- Main function:
-- guildId: string or number
-- playerOrId: Player instance OR Roblox user id (number or numeric string)
-- opts: optional table { cacheTTL = seconds } (must be <= MAX_CACHE_TTL)
-- Returns: inGuild (bool), discordUsers(table or nil), err (string or nil)
function module.IsRobloxInGuildAsync(guildId, playerOrId, opts)
	assert(guildId, "guildId required")
	assert(playerOrId, "playerOrId required")

	-- resolve robloxId
	local robloxId
	if typeof(playerOrId) == "Instance" and playerOrId:IsA("Player") then
		robloxId = playerOrId.UserId
	else
		robloxId = tonumber(playerOrId)
	end
	if not robloxId then return false, nil, "invalid_roblox_id" end

	cleanupCache()

	local cacheTTL = (opts and opts.cacheTTL) or DEFAULT_CACHE_TTL
	if cacheTTL > MAX_CACHE_TTL then cacheTTL = MAX_CACHE_TTL end

	local cacheKey = tostring(guildId) .. ":" .. tostring(robloxId)
	local entry = cache[cacheKey]
	if entry and (os.time() - entry.ts) <= cacheTTL then
		return table.unpack(entry.data)
	end

	local apiKey = getApiKey()
	if not apiKey then
		warn(
			"[RoVerByRoblox] API key not found. Place a server-only ModuleScript named PrivateConfig with ROVER_API_KEY, or use a secure backend."
		)
		return false, nil, "no_api_key"
	end

	local url = ("%s/guilds/%s/roblox-to-discord/%s"):format(
		API_BASE,
		tostring(guildId),
		tostring(robloxId)
	)
	local ok, res = pcall(function()
		return HttpService:RequestAsync {
			Url = url,
			Method = "GET",
			Headers = {
				Authorization = "Bearer " .. apiKey,
				["Content-Type"] = "application/json",
			},
		}
	end)

	if not ok or not res then return false, nil, "request_failed" end

	-- Rate-limit handling (informational; implement queue if you need blocking)
	local remaining =
		tonumber(getHeaderValue(res.Headers, "X-RateLimit-Remaining") or "")
	local resetAfter = tonumber(
		getHeaderValue(res.Headers, "X-RateLimit-Reset-After")
			or getHeaderValue(res.Headers, "Retry-After")
			or ""
	)
	if remaining and remaining == 0 and resetAfter then
		warn(
			("[RoVerByRoblox] Rate limit exhausted. Reset after %s seconds."):format(
				tostring(resetAfter)
			)
		)
	end

	if res.Success and res.StatusCode == 200 then
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(res.Body)
		end)
		if not okDecode or type(decoded) ~= "table" then
			return false, nil, "invalid_json"
		end

		-- The endpoint returns structure with "discordUsers" array and "robloxId"
		local discordUsers = decoded.discordUsers
		local inGuild = (type(discordUsers) == "table" and #discordUsers > 0)

		cache[cacheKey] = {
			ts = os.time(),
			data = { inGuild, discordUsers, nil },
			ttl = cacheTTL,
		}
		return inGuild, discordUsers, nil
	else
		-- Try to decode error
		local errCode = tostring(res.StatusCode)
		local okDecode, decoded = pcall(function()
			return HttpService:JSONDecode(res.Body or "")
		end)
		if okDecode and type(decoded) == "table" and decoded.errorCode then
			errCode = decoded.errorCode
		end

		-- 404 / user_not_found => not in server (cache negative result short time)
		if
			res.StatusCode == 404
			or errCode == "user_not_found"
			or errCode == "bad_request"
		then
			cache[cacheKey] = {
				ts = os.time(),
				data = { false, nil, errCode },
				ttl = cacheTTL,
			}
			return false, nil, errCode
		end

		return false, nil, errCode
	end
end

return module
