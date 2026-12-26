local DataStoreService = game:GetService("DataStoreService")
local Http = game:GetService("HttpService")
local Session = require(script.Parent.Session)
local studio = game:GetService("RunService"):IsStudio()
local store = if studio then nil else DataStoreService:GetDataStore("Bloomwake_v1")
local memory = {}
local Profiles = {}

local function snapshot(data)
	local copy = table.clone(data)
	copy.slots=table.clone(data.slots or {})
	copy.bag=table.clone(data.bag or {})
	copy.pets = {}
	for key, pet in data.pets do
		copy.pets[key] = table.clone(pet)
	end
	return copy
end

local function update(key, transform)
	if studio then
		local result = transform(memory[key])
		if result then
			memory[key] = result
		end
		return result, "locked"
	end
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return store:UpdateAsync(key, transform)
		end)
		if ok then
			return result, "locked"
		end
		warn("Profile I/O", attempt, result)
		if attempt < 3 then
			task.wait(attempt * 1.5)
		end
	end
	return nil, "offline"
end

function Profiles.load(player, rules)
	local key = "u" .. player.UserId
	local token = Http:GenerateGUID(false)
	local result = update(key, function(old)
		return Session.acquire(old, token, os.time(), rules)
	end)
	if not result or result.owner ~= token then
		return nil
	end
	return { key = key, token = token, expires = result.expires, data = snapshot(result.data), rules = rules }
end

function Profiles.save(s, release)
	if release then
		s.closing = true
		while s.busy do
			task.wait(0.1)
		end
	elseif s.busy or s.closing then
		return false, "busy"
	end
	if s.closed then
		return false, "closed"
	end
	s.busy = true
	local data = snapshot(s.data)
	local result, reason = update(s.key, function(old)
		return Session.commit(old, s.token, os.time(), data, release, s.rules)
	end)
	if result then
		s.expires = result.expires
	end
	if release or (not result and reason == "locked") then
		s.closed = true
	end
	s.busy = false
	return result ~= nil, reason
end
return Profiles
