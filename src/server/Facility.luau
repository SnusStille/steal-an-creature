-- Round clock, encounter rolls and cooperative walls. All state local to one server.
return function(C, start, roll)
	local F = { epoch = start, index = -1, phase = "", open = false, gates = {}, entries = {} }
	-- Weighted sizes keep the smallest eggs readable and make giant eggs uncommon.
	local function size(trait, previous)
		local band = roll(100)
		local lo, hi = 75, 94
		if trait == 7 then
			lo, hi = 166, 210
		elseif band > 95 then
			lo, hi = 151, 185
		elseif band > 70 then
			lo, hi = 116, 150
		elseif band > 22 then
			lo, hi = 95, 115
		end
		local value = lo + (roll(hi - lo + 1) - 1) % (hi - lo + 1)
		if value == previous then
			return if value == hi then lo else value + 1
		end
		return value
	end
	function F.respawn(id)
		local old = F.entries[id]
		if not old.active or not F.open then
			return
		end
		local nextEgg = { size = size(old.variant, old.size), active = true, slot = old.slot, variant = old.variant }
		F.entries[id] = nextEgg
		return nextEgg
	end
	-- Each broken door starts a local heat clock. Embers leap from the
	-- previous nest to the nearest exposed shell, following physical slots.
	local climate = { 24, 19, 29, 4, 43, 17, 32 }
	local function coords(realm, id)
		local slot = F.entries[id].slot
		local n = table.find(C.departments[realm], slot)
		local pos = if realm <= 3 then C.nests[n] else ({ { -20, 123 }, { 26, 156 }, { -26, 176 } })[n]
		return if n == 6 then 18 else pos[1], pos[2]
	end
	local function target(i, zone, ready)
		local pool = {}
		local best = math.huge
		for _, id in C.departments[i] do
			local e = F.entries[id]
			if e.active and not e.safe and not ready[id] and not e.deadline then
				if not zone.last then
					table.insert(pool, id)
				else
					local x, z = coords(i, id)
					local a, b = coords(i, zone.last)
					local distance = (x - a) ^ 2 + (z - b) ^ 2
					if distance < best then
						best = distance
						pool = { id }
					end
				end
			end
		end
		if #pool > 0 then
			return pool[roll(#pool)]
		end
	end
	function F.heat(t, ready)
		if not F.open then
			return
		end
		local events = {}
		for i = 1, F.depth do
			local z = F.zones[i]
			z.start = z.start or t
			z.dies = z.dies or z.start + 148 - climate[i]
			z.temp = math.min(160, math.floor(climate[i] + (t - z.start) * (100 - climate[i]) / (z.dies - z.start)))
			z.alive = t < z.dies
			z.nextAt = z.nextAt or z.start + 56 - climate[i] * 0.5
			for _, id in C.departments[i] do
				local e = F.entries[id]
				if e.deadline and t >= e.deadline then
					e.active = false
					e.burnt = true
					e.deadline = nil
					table.insert(events, { id = id, kind = "burnt" })
				end
			end
			if t >= z.nextAt and select(3, C.clock(t, start)) > 8 then
				local id = target(i, z, ready)
				if id then
					F.entries[id].source = z.last or 0
					z.last = id
					z.nextAt = t + (if z.alive then 28 else 13)
					F.entries[id].deadline = t + (if z.alive then 25 else 17)
					table.insert(events, { id = id, kind = "spark" })
				else
					z.nextAt = t + 3
				end
			end
		end
		return events
	end
	function F.cool(id, t, p)
		local e = F.entries[id]
		if not F.open or not e or not e.deadline or t >= e.deadline then
			return false
		end
		e.safe = true
		e.deadline = nil
		local z = F.zones[C.realm(id)]
		local extra = 0
		-- One shared budget per biome. A late save cannot revive a lost mother.
		if p and z.dies and t < z.dies then
			extra = math.min(C.shelter(p), C.shelterLimit - (z.sheltered or 0))
			z.sheltered = (z.sheltered or 0) + extra
			z.dies += extra
		end
		return true, extra
	end
	local function refresh(index)
		F.index = index
		F.zones = {}
		for i = 1, 7 do
			F.zones[i] = { temp = climate[i], alive = true }
		end
		F.depth = 0
		F.gates = table.clone(C.durability)
		local draw = roll(100)
		F.weather = if draw <= 52 then 1 else 2 + math.floor((draw - 53) / 8)
		for zone, group in C.departments do
			if zone == 8 then
				continue
			end
			local shift = if zone == 1 then 0 else roll(#group) - 1
			for i, id in group do
				local chance = C.chances[id] or 100
				local trait = if F.weather == 1
					then (if roll(100) <= 6 then roll(6) + 1 else 1)
					elseif roll(100) <= 30 then F.weather
					else 1
				F.entries[id] = {
					active = roll(100) <= chance,
					variant = trait,
					size = size(trait, F.entries[id] and F.entries[id].size),
					slot = group[1 + (i - 1 + shift) % #group],
				}
			end
		end
	end
	function F.tick(t)
		local index, phase, left = C.clock(t, start)
		local reset = index ~= F.index
		local changed = reset or F.phase ~= phase
		if reset then
			refresh(index)
		end
		F.phase = phase
		F.open = left > 0
		return reset, changed
	end
	function F.access(zone, t)
		local index, _, left = C.clock(t, start)
		return F.open and index == F.index and left > 0 and F.depth >= zone
	end
	-- XP is elapsed work, never the number of prompt presses.
	function F.train(s, t, stat)
		if s.run or s.trial or (stat ~= "tempo" and stat ~= "sprint") or t < (s.exercise or 0) then
			return false
		end
		local p = s.p
		if p[stat] >= C.trainingLimit then
			return false
		end
		s.exercise = t + 1 - math.clamp(t - (s.exercise or t), 0, 0.12)
		local key = stat .. "XP"
		p[key] += 10 + (p.bag["2"] or 0)
		local cost = C.cost(p[stat])
		if p[key] < cost then
			return true, false
		end
		p[stat] += 1
		p[key] = if p[stat] == C.trainingLimit then 0 else p[key] - cost
		if stat == "tempo" then
			p.strength = math.min(999, p.strength + 1)
		end
		return true, true
	end
	function F.strike(s, i, t, chip)
		if
			i ~= F.depth + 1
			or not F.access(i - 1, t)
			or not F.gates[i]
			or s.run
			or s.trial
			or not s.pos
			or t < (s.impact or 0)
			or math.abs(s.pos.X) > 13
			or math.abs(s.pos.Z + C.gate(i)) > 14
		then
			return
		end
		local p = s.p
		if chip then
			if (p.bag["6"] or 0) < 1 then
				return
			end
			p.bag["6"] -= 1
		end
		s.impact = t + C.strikeDelay(p)
		local damage = math.min(F.gates[i], 2 + p.strength + (if chip then 50 else 0))
		F.gates[i] -= damage
		if F.gates[i] == 0 then
			F.depth = i
			F.zones[i].start = t
		end
		return damage
	end
	F.tick(start)
	return F
end
