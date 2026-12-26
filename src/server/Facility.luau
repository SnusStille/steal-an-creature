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
	-- A single wind-driven ember travels from biome to biome, never targeting
	-- an unopened biome or a claimed egg. A dash cools the shell for this round.
	function F.heat(t, ready)
		if not F.open then
			return
		end
		local id = F.burning
		if id then
			local e = F.entries[id]
			if t >= e.deadline then
				e.active = false
				e.burnt = true
				e.deadline = nil
				F.burning = nil
				return "burnt", id
			end
		elseif t >= F.nextEmber and F.depth > 0 and select(3, C.clock(t, start)) > 28 then
			F.nextEmber = t + 46
			local available = {}
			for i = 1, F.depth do
				for _, key in C.departments[i] do
					local e = F.entries[key]
					if e.active and not e.safe and not ready[key] then
						table.insert(available, key)
					end
				end
			end
			if #available > 0 then
				id = available[roll(#available)]
				F.entries[id].deadline = t + 22
				F.burning = id
				return "spark", id
			end
		end
	end
	function F.cool(id, t)
		if not F.open or not id or F.burning ~= id then
			return false
		end
		local e = F.entries[id]
		if t >= e.deadline then
			return false
		end
		e.safe = true
		e.deadline = nil
		F.burning = nil
		return true
	end
	local function refresh(index)
		F.index = index
		F.burning = nil
		F.nextEmber = start + index * (C.round.open + C.round.rise + C.round.fall) + 60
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
	function F.train(s, t, stat)
		if s.run or s.trial or t < (s.exercise or 0) then
			return false
		end
		s.exercise = t + 0.38
		local p = s.p
		if stat == "tempo" or stat == "sprint" then
			if p[stat] >= C.trainingLimit then
				return false
			end
			p[stat] += 1
			return 1
		elseif stat and stat ~= "strength" then
			return false
		end
		local n = math.min(1 + (p.bag["2"] or 0), 999 - p.strength)
		if n <= 0 then
			return false
		end
		p.strength += n
		return n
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
		end
		return damage
	end
	F.tick(start)
	return F
end
