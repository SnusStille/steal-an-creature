local C = require("../src/shared/Catalog")
local R = require("../src/server/Rules")(C)
local function player(id)
	local s = { player = { Name = "Test" .. id }, p = R.new(), sample = id, here = true }
	R.hatch(s.p, 1)
	R.hatch(s.p, 2)
	return s
end
local a, b, c = player(1), player(2), player(1)
local market = require("../src/server/Exchange")({ a, b, c }, function(s)
	return s.here
end, function() end)
local function list(s, t)
	market.request(s, "List", nil, t)
end
list(a, 0)
list(c, 0)
assert(not market.view(a).receive)
market.cancel(c)
local old = market.view(a).token
list(b, 1)
local key = market.view(a).token
assert(old ~= key and market.view(a).receive == 2 and market.view(b).receive == 1)
for _, token in { old, {}, math.huge, "1", 0 / 0 } do
	market.request(a, "Confirm", token, 2)
end
market.request(c, "Confirm", key, 2)
assert(not market.view(a).accepted)
market.request(a, "Confirm", key, 3)
market.request(a, "Confirm", key, 3)
assert(a.sample == 1 and b.sample == 2 and a.p.pets["2"].bonds == 1)
b.here = false
market.request(b, "Confirm", key, 3)
assert(not a.listing and a.sample == 1)
b.here = true
list(a, 10)
list(b, 10)
market.tick(a, 71)
assert(not b.listing and a.sample == 1)
list(a, 90)
list(b, 90)
local fresh = market.view(a).token
market.request(a, "Confirm", key, 91)
assert(not market.view(a).accepted)
market.request(a, "Cancel", fresh, 91)
assert(not b.listing)
list(a, 100)
list(b, 100)
fresh = market.view(a).token
for _ = 1, 2 do
	market.request(a, "Confirm", fresh, 101)
	market.request(b, "Confirm", fresh, 101)
end
assert(not a.sample and not b.sample and a.p.pets["2"].bonds == 2 and b.p.pets["1"].bonds == 2)
assert(a.p.nectar == 30 and b.p.nectar == 30)
print(
	"Exchange: incompatibility, forgery, single consent, disconnect, expiry, cancel, stale token, dual confirm and replay passed"
)
