-- Round clock, encounter rolls and cooperative walls. All state local to one server.
return function(C, start, roll)
	local F = { epoch = start, index = -1, phase = "", open = false, gates = {}, entries = {} }
	local function refresh(index)
		F.index = index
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
				local chance = if id == 29 then 8 elseif id == 28 then 20 else 100
				local trait = if F.weather == 1
					then (if roll(100) <= 6 then roll(6) + 1 else 1)
					elseif roll(100) <= 30 then F.weather
					else 1
				F.entries[id] = {
					active = roll(100) <= chance,
					variant = trait,
					size = if trait == 7 then 145 else 90 + roll(21) - 1,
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
