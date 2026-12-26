local C = require("../src/shared/Catalog")
local R = require("../src/server/Rules")(C)
local X = require("../src/server/Expedition")(C, R)
local build = require("../src/server/Facility")
local V = require("@lune/roblox").Vector3.new
local function low()
	return 1
end
local function high(n)
	return n
end
local f = build(C, 90, low)
assert(f.entries[28].active and f.entries[29].active and f.weather == 1)
local rare = build(C, 90, high)
assert(not rare.entries[28].active and not rare.entries[29].active and rare.weather == 7)
local split = 0
for roll = 1, 100 do
	local cfg = build(C, 0, function(n)
		return (roll - 1) % n + 1
	end)
	if cfg.weather > 1 then
		split += 1
	end
	for _, id in { 28, 29 } do
		assert(cfg.entries[id].active == (roll <= (if id == 29 then 8 else 20)))
	end
end
assert(split == 48)
local p = R.new()
local s = X.join(p, 90)
X.reset(s, V(0, 0, 18), 90)
assert(not f.strike(s, 1, 92))
for i = 1, 40 do
	assert(f.train(s, 92 + i))
end
for i = 1, 7 do
	s.pos = V(0, 0, -C.gate(i) + 5)
	assert(not f.strike(s, i + 1, 140 + i * 22))
	assert(not f.strike(s, i, 140 + i * 22, true))
	for k = 1, 20 do
		if f.gates[i] == 0 then
			break
		end
		assert(f.strike(s, i, 140 + i * 22 + k))
	end
	assert(f.gates[i] == 0 and f.access(i, 320))
end
assert(not f.access(1, 376))
f.tick(376)
assert(f.phase == "Collapse" and not f.open)
f.tick(383)
assert(f.phase == "Rebuilding")
f.tick(390)
assert(f.depth == 0 and f.open and f.index == 1 and p.strength == 41)
f.tick(390 + 300 * 4)
assert(f.index == 5 and f.gates[7] == 720)
p.bag = nil
p.slots = nil
p.strength = nil
p.fx = nil
p.music = nil
p.bank = nil
assert(R.valid(p))
R.prepare(p)
assert(R.valid(p))
R.hatch(p, 2)
assert(R.command(p, "Favorite", 2) and R.command(p, "Place", 2))
assert(R.command(p, "Lock", 2))
R.credit(p, 150)
assert(not R.command(p, "Evolve", 2) and not R.command(p, "Use", 3))
assert(R.command(p, "Lock", 2))
for n = 1, 4 do
	s.entry = { size = 145, variant = 7 }
	R.reward(s, 2)
end
assert(p.pets["2"].size == 145 and p.pets["2"].variant == 7)
assert(p.bag["1"] == 2 and R.command(p, "Use", 3) and p.bag["3"] == 1)
assert(R.command(p, "Use", 4) and not R.command(p, "Use", 4))
assert(not R.command(p, "Use", 1 / 0) and R.valid(p))
p.slots["2"] = 2
assert(not R.valid(p))
print(
	"Facility: seven gates, 100 probability draws, cycle skips, legacy saves, inventory, locks, slots, crafting and stack limits passed"
)

local collector = R.new()
for j, group in C.departments do
	if j > 7 then
		break
	end
	for n, id in group do
		local note = R.hatch(collector, id)
		assert((note:find("crest unlocked", 1, true) ~= nil) == (n == #group))
		assert(not R.hatch(collector, id):find("crest unlocked", 1, true))
	end
	local mask, total = C.crests(collector)
	assert(mask == 2 ^ j - 1 and total == j and R.valid(collector))
end
print("Collection: seven permanent plot crests, no duplicate unlocks and full keeper rank passed")

local runner = R.new()
runner.sprint = nil
runner.tempo = nil
assert(R.valid(runner))
R.prepare(runner)
local trainee = X.join(runner, 0)
local course = build(C, 0, low)
trainee.pos = V(0, 0, -C.gate(1) + 7)
assert(C.speed(runner) == 17 and C.strikeDelay(runner) == 0.4)
for i = 1, C.trainingLimit do
	assert(course.train(trainee, i, "tempo"))
	assert(not course.train(trainee, i + 0.01, "sprint"))
	assert(course.train(trainee, i + 0.5, "sprint"))
end
assert(C.speed(runner) == 23 and C.strikeDelay(runner) == 0.2 and runner.strength == 1)
assert(not course.train(trainee, 35, "tempo") and not course.train(trainee, 36, "sprint"))
assert(course.strike(trainee, 1, 37) and not course.strike(trainee, 1, 37.18) and course.strike(trainee, 1, 37.21))
assert(R.valid(runner))
runner.tempo = C.trainingLimit + 1
assert(not R.valid(runner))
print("Training: legacy ranks, separate caps, movement budget and max punch cadence passed")

do
	local bag = R.new()
	for id = 1, 6 do
		R.give(bag, id, 1)
	end
	for _, bad in { 2, 1, -1, 88, "3", false, {}, 0.55, 0 / 0 } do
		assert(not R.command(bag, "Sell", bad))
	end
	for _, id in C.sellable do
		local base = bag.nectar
		assert(R.command(bag, "Sell", id))
		assert(not R.command(bag, "Sell", id))
		assert(bag.nectar == base + C.sellPrice[id] and bag.bag[tostring(id)] == 0)
	end
	bag.nectar = 1e9
	R.give(bag, 3, 1)
	assert(not R.command(bag, "Sell", 3) and bag.bag["3"] == 1)
	assert(bag.bag["1"] == 1 and bag.bag["2"] == 1 and R.valid(bag))
	print("Supply sales: depleted stock, malformed IDs, permanent equipment and wallet cap passed")
end

do
	assert(C.round.open + C.round.rise + C.round.fall == 300)
	assert(C.sighting(29) == "Divine  •  Sky Islands" and C.sighting(28) == "Eternal  •  The Void")
	local zone = build(C, 0, low)
	local first = zone.entries[1]
	local second = zone.respawn(1)
	assert(first.size == 75 and second.size == 76 and first ~= second)
	assert(not zone.heat(60, {}))
	zone.depth = 1
	local why, id = zone.heat(61, { [1] = 80 })
	assert(why == "spark" and id == 2 and zone.entries[id].deadline == 83)
	assert(not zone.cool(1, 63) and zone.cool(id, 82.99) and not zone.cool(id, 82.99))
	assert(not zone.heat(106, {}))
	local _, hot = zone.heat(107, {})
	assert(hot == 1 and not zone.cool(hot, 129))
	assert(zone.heat(129, {}) == "burnt" and not second.active and second.burnt and not zone.respawn(hot))
	assert(not zone.heat(269, {}))
	zone.tick(300)
	assert(
		zone.depth == 0 and zone.entries[1].active and not zone.entries[1].burnt and zone.entries[1].size ~= second.size
	)
	local g = build(C, 0, high)
	assert(g.entries[1].size == 185 and g.respawn(1).size == 151)
	g.entries[1].variant = 7
	assert(g.respawn(1).size == 210)
	print("Nests: rerolls, 300s reset, live-only targeting, cooldown, save, burnout and deadline passed")
end

do
	local p = R.new()
	local s = { p = p, entry = { variant = 1, size = 75, rescued = true } }
	R.hatch(p, 1)
	assert(R.reward(s, 1) == 10 and p.pets["1"].size == 75)
	p.slots["1"] = 1
	local before = p.nectar
	for _ = 1, 4 do
		R.pulse(p)
	end
	assert(p.nectar == before + 3 and p.bank == 3 and R.valid(p))
	for _, size in { 147, 115 } do
		R.hatch(p, 1)
		s.entry = { variant = 1, size = size }
		R.reward(s, 1)
	end
	assert(C.income(p) == 1.47 and R.command(p, "Lock", 1))
	s.entry = { size = 210, variant = 7 }
	R.reward(s, 1)
	assert(C.income(p) == 1.47)
	R.pulse(p)
	assert(p.bankRemainder == 47 and p.yieldRemainder == 47 and R.valid(p))
	p.yieldRemainder = 100
	assert(not R.valid(p))
	print("Size income: hot rescue bonus, fractional wallet and plot, upgrades, locks and save limits passed")
end
