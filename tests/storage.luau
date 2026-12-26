-- Fault injection against the actual non-Studio branch of Profiles in the place.
local r = require("@lune/roblox")
local d = r.deserializePlace(require("@lune/fs").readFile("StealACreature.rbxl"))
local luau = require("@lune/luau")
local R = require("../src/server/Rules")(require("../src/shared/Catalog"))
local count, errors, guid, mode = 0, 0, 0, "down"
local db = {}
function db:UpdateAsync(k, fn)
	count += 1
	if mode == "down" then
		error("simulated outage")
	end
	local nextValue = fn(self[k])
	if nextValue then
		self[k] = nextValue
	end
	if mode == "ambiguous" then
		mode = "ok"
		error("response lost")
	end
	return nextValue
end
local sv = {
	DataStoreService = {
		GetDataStore = function()
			return db
		end,
	},
	HttpService = {
		GenerateGUID = function()
			guid += 1
			return tostring(guid)
		end,
	},
	RunService = {
		IsStudio = function()
			return false
		end,
	},
}
local env = {
	game = {
		GetService = function(_, k)
			return sv[k]
		end,
	},
	task = { wait = function() end },
	warn = function()
		errors += 1
	end,
	script = d.ServerScriptService.Bloom.Profiles,
	require = function(m)
		return luau.load(m.Source)()
	end,
}
local profiles = luau.load(env.script.Source, { environment = env })()
local plr = { UserId = 1 }
db.u1 = { data = R.new() }
db.u1.data.nectar = 34
assert(not profiles.load(plr, R) and db.u1.data.nectar == 34 and count == 3)
mode = "ambiguous"
local s = assert(profiles.load(plr, R))
assert(s.data.nectar == 34 and count == 5)
assert(not profiles.load(plr, R))
R.hatch(s.data, 1)
assert(db.u1.data.nectar == 34)
mode = "down"
local ok, why = profiles.save(s, false)
assert(not ok and why == "offline" and db.u1.data.nectar == 34)
mode = "ok"
assert(profiles.save(s, false))
assert(db.u1.data.nectar == 49 and not s.closed)
db.u1.owner = "other"
local saved, reason = profiles.save(s, true)
assert(not saved and reason == "locked" and db.u1.owner == "other")
db.u1 = { data = { version = 7 } }
assert(not profiles.load(plr, R) and db.u1.data.version == 7)
assert(errors == 7)
print(
	"Embedded Profiles: load failure, lost response, concurrent owner, failed save, retry, fencing and unknown schema passed"
)
