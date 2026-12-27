local C = require("../src/shared/Catalog")
local R = require("../src/server/Rules")(C)
local X = require("../src/server/Expedition")(C, R)
local Session = require("../src/server/Session")
local titan = require("../src/server/Titan")(C, R)
local rb = require("@lune/roblox")
local V = rb.Vector3.new
local origin = V(0, 0, 0)
local passed = 0
local function test(name, fn)
	fn()
	passed += 1
	print("ok", passed, name)
end
test("onboarding, gates and deterministic hatches", function()
	local p = R.new()
	assert(R.valid(p) and C.count(p) == 0 and C.income(p) == 0)
	assert(not R.claim(p, 7, 0, {}))
	assert(R.claim(p, 1, 0, {}))
	R.hatch(p, 1)
	assert(p.equip == 1 and p.nectar == 15 and C.income(p) == 1)
	R.hatch(p, 1)
	assert(C.count(p) == 1 and p.pets["1"].bonds == 2)
	R.hatch(p, 2)
	assert(R.claim(p, 7, 0, {}))
	assert(not R.claim(p, 13, 0, {}))
	for id = 3, 5 do
		R.hatch(p, id)
	end
	assert(R.claim(p, 13, 0, {}))
end)
test("shared cooldown rejects simultaneous duplicate pickup", function()
	local ready = {}
	local a, b = R.new(), R.new()
	assert(R.claim(a, 1, 10, ready))
	assert(not R.claim(b, 1, 10, ready))
	assert(not R.claim(b, 1, 21.99, ready))
	assert(R.claim(b, 1, 22, ready))
end)
test("bad requests cannot grant currency, equip, or trade", function()
	local p = R.new()
	for _, v in { math.huge, 0 / 0, -1, 1.5, {}, 0, 19, 30, "1", false } do
		assert(not R.command(p, "Evolve", v))
		assert(not R.command(p, "Equip", v))
		assert(not R.command(p, "Buy", v))
		assert(not R.claim(p, v, 0, {}))
	end
	assert(not R.command(p, "Trade", 1) and not R.command(p, "Buy", "Boots"))
	assert(p.nectar == 0 and p.equip == 0 and C.count(p) == 0)
end)
test("income, upgrades, aura, stages and non-destructive fusion", function()
	local p = R.new()
	R.hatch(p, 2)
	R.hatch(p, 7)
	assert(C.speed(p) == 19 and C.income(p) == 1.25)
	R.credit(p, 1500)
	assert(not R.command(p, "Fuse"))
	assert(R.command(p, "Evolve", 2) and R.command(p, "Evolve", 7))
	assert(not R.command(p, "Evolve", 2))
	assert(R.command(p, "Fuse") and C.count(p) == 3)
	assert(not R.command(p, "Fuse"))
	R.hatch(p, 2)
	R.hatch(p, 2)
	assert(R.command(p, "Evolve", 2) and R.command(p, "Aura", 2))
	assert(R.command(p, "Buy", "Boots") and C.speed(p) == 22)
	assert(R.command(p, "Buy", "Habitat") and C.income(p) == 7.5)
	assert(R.command(p, "Evolve", 19))
	assert(p.pets["19"].stage == 2)
	assert(R.command(p, "Evolve", 19))
	assert(R.command(p, "Equip", 19) and C.power(p, "Gust") == 3)
	assert(R.valid(p))
end)
test("server movement envelope, rate limit and dash", function()
	local s = X.join(R.new(), 0)
	for _ = 1, 8 do
		assert(X.limit(s, 0))
	end
	assert(not X.limit(s, 0) and X.limit(s, 0.25))
	X.reset(s, origin, 0)
	assert(not X.observe(s, V(109, 0, 0), 1))
	assert(X.dash(s, 1) and not X.dash(s, 1.1))
	assert(not X.take(s, 1, V(109, 0, 0), 1, {}))
	assert(X.observe(s, V(3, 0, 0), 1.1))
end)
test("one refill per chase, only near the shortcut", function()
	local s = X.join(R.new(), 0)
	X.reset(s, V(0, 0, -109), 0)
	assert(X.take(s, 1, s.pos, 1, {}))
	assert(X.dash(s, 1))
	assert(not X.refill(s, origin, 2))
	assert(X.refill(s, s.pos, 2) and X.dash(s, 2))
	assert(not X.refill(s, s.pos, 3))
end)
test("nearby teammate distraction is bounded and non-repeatable", function()
	local a, b = X.join(R.new(), 0), X.join(R.new(), 0)
	X.reset(a, V(0, 0, -109), 0)
	X.reset(b, origin, 0)
	assert(X.take(a, 1, a.pos, 1, {}))
	assert(not X.assist(a, a, 2) and not X.assist(b, a, 2))
	b.pos = a.pos
	assert(X.assist(b, a, 2) and a.run.grace == 3.4)
	assert(not X.assist(b, a, 3))
end)
test("Griffin radius and Stalker repel are equipped, stage-scaled and single-use", function()
	local p = R.new()
	R.hatch(p, 4)
	R.hatch(p, 6)
	assert(C.fireRadius(p) == 14 and C.repel(p) == 0)
	p.pets["4"].stage = 3
	assert(C.fireRadius(p) == 18)
	p.equip = 6
	assert(C.repel(p) == 6 and C.fireRadius(p) == 12)
	p.pets["6"].stage = 3
	local s = X.join(p, 0)
	X.reset(s, V(0, 0, -109), 0)
	assert(X.take(s, 1, s.pos, 1, {}))
	s.run.guard = s.pos
	assert(X.step(s, 2, 0.1) == "shield")
	assert(math.abs((s.run.guard - s.pos).Magnitude - 10) < 0.01)
	assert(s.run.shield == 0)
	s.run.guard = s.pos
	assert(X.step(s, 5.1, 0.1) == "lost")
end)
test("guardian capture, shield and recovery", function()
	for _, id in { 0, 1 } do
		local p = R.new()
		if id == 1 then
			R.hatch(p, 1)
		end
		local s = X.join(p, 0)
		X.reset(s, V(0, 0, -109), 0)
		assert(X.take(s, 1, s.pos, 1, {}))
		local shields, lost = 0, 0
		for n = 1, 60 do
			local kind = X.step(s, 1 + n * 0.1, 0.1)
			if kind == "shield" then
				shields += 1
			end
			if kind == "lost" then
				lost += 1
			end
		end
		assert(lost == 1 and shields == id and p.catches == id and not s.run)
	end
end)
test("all 28 lab rescues via first gate or EVAC without duplicate grants", function()
	local d = rb.deserializePlace(require("@lune/fs").readFile("SaveAnEgg.rbxl"))
	local nodes = d.Workspace.Bloomwake.Nodes
	local p = R.new()
	for id = 1, 29 do
		if id == 19 then
			continue
		end
		local i = C.realm(id)
		local m = rb.CFrame.identity
		local s = X.join(p, 0)
		local nest = nodes["Egg" .. id].CFrame.Position * V(1, 0, 1)
		if C.sealed(id) then
			X.reset(s, nest, 0)
			assert(not X.take(s, id, nest, 1, {}))
			for k = 1, 2 do
				local point = nodes["Seal" .. i .. "_" .. k].CFrame.Position * V(1, 0, 1)
				assert(not X.attune(s, i, k, point, 1))
				X.reset(s, point, 0)
				if k == 1 then
					assert(not X.attune(s, i, 2, point, 1))
				end
				assert(X.attune(s, i, k, point, 1))
			end
		end
		X.reset(s, nest, 0)
		assert(X.take(s, id, nest, 1, {}))
		local dest = if i == 1 then m * V(0, 0, -98) else nodes["Exit" .. i].CFrame.Position * V(1, 0, 1)
		for k = 1, 160 do
			local t = 1 + k * 0.1
			X.dash(s, t)
			local distance = (s.pos - dest).Magnitude
			if distance < 4 and i > 1 and t >= 1.75 then
				s.run.evacuated = true
			end
			if distance < 0.05 and i == 1 then
				dest = origin
				distance = s.pos.Magnitude
			end
			local nextPos = if distance < 0.05
				then s.pos
				else s.pos + (dest - s.pos).Unit * math.min(distance, 0.1 * X.speed(s, t))
			assert(X.observe(s, nextPos, t))
			local kind = X.step(s, t, 0.1)
			if kind == "hatch" then
				break
			end
			assert(kind ~= "lost", "lost route " .. id)
		end
		assert(not s.run and p.catches == math.min(id, if id > 19 then id - 1 else id) and C.count(p) == p.catches)
		local catches = p.catches
		assert(X.step(s, 19, 0.1) == nil and p.catches == catches)
	end
end)
test("cooperative event boundaries, one payout and no bystander payout", function()
	local a, b, c = { UserId = 1 }, { UserId = 2 }, { UserId = 3 }
	local online = { [a] = { p = R.new() }, [b] = { p = R.new() }, [c] = { p = R.new() } }
	assert(#titan:contribute(299, 1, online) == 0)
	assert(#titan:contribute(300, 1, online) == 0)
	assert(#titan:contribute(301, 2, online) == 2)
	assert(#titan:contribute(302, 2, online) == 0)
	assert(online[a].p.nectar == 30 and online[c].p.nectar == 0)
	assert(#titan:contribute(390, 3, online) == 0)
	assert(#titan:contribute(600, 1, online) == 0)
end)
test("restart, ownership fencing, stale or invalid saves", function()
	local old = Session.acquire(nil, "one", 0, R)
	assert(not Session.acquire(old, "two", 1, R))
	assert(not Session.commit(old, "two", 1, R.new(), true, R))
	local p = R.new()
	R.hatch(p, 2)
	old = Session.commit(old, "one", 30, p, false, R)
	assert(not Session.commit(old, "one", 181, R.new(), false, R))
	local two = Session.acquire(old, "two", 181, R)
	assert(two.data.pets["2"].stage == 1)
	assert(not Session.commit(two, "one", 182, R.new(), true, R))
	local saved = Session.commit(two, "two", 182, p, true, R)
	assert(Session.acquire(saved, "three", 183, R).data.nectar == 15)
	assert(not Session.acquire({ data = {} }, "bad", 184, R))
	p.pets["2"].stage = 4
	assert(not Session.commit(two, "two", 183, p, true, R))
end)
test("Bushfox trail, version 1 compatibility and one-time bonus", function()
	local p = R.new()
	p.trail = nil
	assert(R.valid(p) and not R.collect(p, 1))
	R.hatch(p, 2)
	assert(not R.collect(p, 2))
	assert(R.collect(p, 1) and not R.collect(p, 1))
	assert(R.collect(p, 2) and R.collect(p, 3))
	assert(not R.collect(p, 3) and p.nectar == 55 and p.pets["2"].bonds == 2)
	local s = X.join(p, 0)
	assert(X.dash(s, 7) and s.charge == 12)
	assert(R.command(p, "Equip", 2))
	assert(X.dash(s, 13) and s.charge == 19)
	p.trail = 4
	assert(not R.valid(p))
end)
test("Firefly Dash only records valid finishes and preserves faster scores", function()
	local course = { V(0, 0, -12), V(33, 0, -16), V(13, 0, -50), origin }
	local trial = require("../src/server/Firefly")(C, course)
	local p = R.new()
	local s = X.join(p, 0)
	X.reset(s, origin, 0)
	assert(not trial.begin(s, 1))
	R.hatch(p, 2)
	assert(not trial.begin(s, 1))
	p.trail = 3
	assert(trial.begin(s, 1) and not trial.begin(s, 2))
	s.pos = course[1]
	assert(trial.step(s, 3) == "stop" and not s.trial)
	s.pos = origin
	assert(trial.begin(s, 4))
	assert(trial.step(s, 38) == "stop" and not p.firefly)
	local function lap(duration)
		assert(trial.begin(s, 40))
		s.pos = course[2]
		assert(not trial.step(s, 43) and s.trial.nextPoint == 1)
		for i, pos in course do
			s.pos = pos
			local kind = trial.step(s, 43 + duration * i / 4)
			assert(kind == (if i < 4 then "split" elseif duration < 3 then "stop" else "finish"))
		end
		assert(not s.trial and not trial.step(s, 60))
	end
	lap(2)
	assert(not p.firefly)
	lap(11)
	assert(p.firefly == 110 and C.medal(p.firefly) == "Bronze")
	lap(8.4)
	assert(p.firefly == 84 and C.medal(p.firefly) == "Silver")
	lap(6.7)
	lap(8)
	assert(C.medal(p.firefly) == "Gold" and p.firefly == 67 and R.valid(p))
	assert(p.nectar == 15 and p.pets["2"].bonds == 1)
	for _, invalid in { 0, 29, 45.5, 301, "50", math.huge, 0 / 0 } do
		p.firefly = invalid
		assert(not R.valid(p))
	end
end)
print("Rule groups passed:", passed)
local t = os.clock()
local s = X.join(R.new(), 0)
X.reset(s, V(0, 0, -105), 0)
for i = 1, 100000 do
	if not s.run then
		X.take(s, 1, s.pos, i * 0.1, {})
	end
	X.step(s, i * 0.1, 0.1)
end
print(string.format("100000 isolated chase ticks: %.3f seconds", os.clock() - t))
