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
p.strength = 141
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
assert(f.depth == 0 and f.open and f.index == 1 and p.strength == 141)
f.tick(390 + 300 * 4)
assert(f.index == 5 and f.gates[7] == 2650)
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
assert(R.command(p, "Favorite", 2) and p.slots["1"] == 2)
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
local seconds = 0
for _, skill in { "tempo", "sprint" } do
	local started = seconds
	for level = 1, C.trainingLimit do
		while runner[skill] < level do
			seconds += 1
			assert(course.train(trainee, seconds, skill))
			assert(not course.train(trainee, seconds + 0.01, skill))
			assert(R.valid(runner))
		end
		if level == 1 then
			assert(seconds - started == 5)
		end
	end
	assert(seconds - started > 6000)
	assert(not course.train(trainee, seconds + 1, skill))
end
assert(C.speed(runner) == 32 and math.abs(C.strikeDelay(runner) - 0.14) < 0.00001 and runner.strength == 51)
course.gates[1] = 170
assert(course.strike(trainee, 1, 37) and not course.strike(trainee, 1, 37.13) and course.strike(trainee, 1, 37.15))
print("Training: both skills reach 50 in", seconds / 2, "seconds each")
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
	assert(#zone.heat(60, {}) == 0)
	zone.depth = 2
	zone.zones[1].start = 0
	zone.zones[2].start = 10
	local cue = zone.heat(44, { [1] = 80 })
	assert(#cue == 1 and cue[1].id == 2 and cue[1].kind == "spark")
	assert(zone.entries[2].deadline == 69 and zone.zones[1].temp > zone.zones[2].temp)
	assert(not zone.cool(1, 63) and zone.cool(2, 68.99) and not zone.cool(2, 68.99))
	assert(zone.heat(69, {})[1].id == 7)
	assert(zone.heat(72, {})[1].id == 1 and not zone.cool(1, 97))
	assert(zone.entries[1].source == 2)
	assert(#zone.heat(97, {}) == 3 and not second.active and second.burnt and not zone.respawn(1))
	zone.heat(124, {})
	assert(not zone.zones[1].alive and zone.zones[2].alive)
	assert(zone.zones[1].temp == 100)
	for t = 125, 280 do
		zone.heat(t, {})
	end
	assert(zone.entries[2].active and zone.entries[2].safe and not zone.zones[2].alive)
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
	for _ = 1, 20 do
		R.pulse(p)
	end
	assert(p.nectar == before + 3 and p.bank == nil and R.valid(p))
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
	assert(p.payroll == 147 and R.valid(p))
	p.payroll = 500
	assert(not R.valid(p))
	print("Size income: hot rescue bonus, fractional payroll, upgrades, locks and save limits passed")
end

do
	local p = R.new()
	R.hatch(p, 1)
	p.slots = {}
	p.payroll = nil
	p.bank, p.bankRemainder, p.yieldRemainder = 20, 68, 65
	for i = 1, 2 do
		R.prepare(p)
	end
	assert(p.nectar == 36 and p.payroll == 165 and not p.bank and p.slots["1"] == 1)
	R.reward({ p = p, entry = { variant = 1, size = 100, blessed = true } }, 1)
	assert(C.income(p) == 1.25)
	R.reward({ p = p, entry = { variant = 1, size = 100, blessed = false } }, 1)
	assert(C.income(p) == 1.25 and R.command(p, "Place", 1))
	R.prepare(p)
	assert(C.income(p) == 0 and R.pulse(p) == 0)
	assert(not R.command(p, "Claim", 1))
	for i = 2, 6 do
		R.hatch(p, i)
	end
	local before = p.nectar
	assert(R.command(p, "Claim", 1) and not R.command(p, "Claim", 1))
	assert(p.nectar == before + 60 and R.valid(p))
	print("Economy: old chest migration, no double credit, blessing, recall and one-time collection reward passed")
end

do
	local f = build(C, 0, low)
	f.depth = 1
	f.zones[1].start = 0
	f.heat(44, {})
	local z = f.zones[1]
	local starting = z.dies
	local p = R.new()
	R.hatch(p, 5)
	assert(p.equip == 5 and C.shelter(p) == 4)
	local ok, bonus = f.cool(1, 45, p)
	assert(ok and bonus == 4 and not f.cool(1, 45, p))
	assert(z.dies == starting + 4 and z.alive)
	p.pets["5"].stage = 3
	for i, extra in { 8, 4, 0 } do
		f.entries[i + 1].deadline = 60
		local saved, gain = f.cool(i + 1, 50, p)
		assert(saved and gain == extra)
	end
	assert(z.dies == starting + C.shelterLimit)
	local missed = build(C, 0, low)
	missed.depth = 1
	missed.zones[1].start = 0
	missed.heat(124, {})
	local _, added = missed.cool(1, 125, p)
	assert(added == 0 and not missed.zones[1].alive)
	f.tick(300)
	assert(not f.zones[1].sheltered)
	print("Ancient Antler: one bonus per fire, shared cap, no revival and round reset passed")
end
