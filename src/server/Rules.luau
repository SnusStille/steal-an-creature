-- Pure, non-yielding transactions. No remote may supply a price or a reward.
return function(C)
	local R = {}
	function R.new()
		return {
			version = 1,
			strength = 1,
			tempo = 0,
			sprint = 0,
			sprintXP = 0,
			tempoXP = 0,
			payroll = 0,
			slots = {},
			bag = {},
			music = 50,
			fx = 75,
			trail = 0,
			nectar = 0,
			equip = 0,
			pets = {},
			Boots = 0,
			Habitat = 0,
			Lantern = 0,
			catches = 0,
			titan = -1,
			reduced = false,
			sound = true,
		}
	end
	local function int(x, lo, hi)
		return type(x) == "number" and x % 1 == 0 and x >= lo and x <= hi
	end
	function R.valid(p)
		if
			type(p) ~= "table"
			or p.version ~= 1
			or (p.trail ~= nil and not int(p.trail, 0, 3))
			or (p.firefly ~= nil and (p.trail ~= 3 or not int(p.firefly, 30, C.lapLimit * 10)))
			or type(p.pets) ~= "table"
			or not int(p.nectar, 0, 1e9)
			or not int(p.catches, 0, 1e12)
			or not int(p.titan, -1, 1e12)
			or type(p.sound) ~= "boolean"
			or type(p.reduced) ~= "boolean"
			or not int(p.equip, 0, #C.species)
			or (p.equip ~= 0 and not p.pets[tostring(p.equip)])
		then
			return false
		end
		for k, limits in
			{
				strength = { 1, 999 },
				tempo = { 0, C.trainingLimit },
				sprint = { 0, C.trainingLimit },
				bank = { 0, 1000000 },
				sprintXP = { 0, C.cost(49) - 1 },
				tempoXP = { 0, C.cost(49) - 1 },
				payroll = { 0, 499 },
				claimed = { 0, 127 },
				yieldRemainder = { 0, 99 },
				bankRemainder = { 0, 99 },
				music = { 0, 100 },
				fx = { 0, 100 },
			}
		do
			if p[k] ~= nil and not int(p[k], limits[1], limits[2]) then
				return false
			end
		end
		if p.slots ~= nil then
			if type(p.slots) ~= "table" then
				return false
			end
			local seen = {}
			for k, id in p.slots do
				if
					(k ~= "1" and k ~= "2" and k ~= "3")
					or not int(id, 1, #C.species)
					or not p.pets[tostring(id)]
					or seen[id]
				then
					return false
				end
				seen[id] = true
			end
		end
		if p.bag ~= nil then
			if type(p.bag) ~= "table" then
				return false
			end
			for k, v in p.bag do
				if
					type(k) ~= "string"
					or not int(tonumber(k), 1, #C.bag)
					or tostring(tonumber(k)) ~= k
					or not int(v, 0, if k == "2" then 3 else 999)
				then
					return false
				end
			end
		end
		for key, prices in C.price do
			if not int(p[key], 0, #prices) then
				return false
			end
		end
		for k, pet in p.pets do
			local id = type(k) == "string" and tonumber(k)
			if
				not int(id, 1, #C.species)
				or tostring(id) ~= k
				or type(pet) ~= "table"
				or not int(pet.stage, 1, 3)
				or not int(pet.bonds, 1, 1e12)
				or type(pet.aura) ~= "boolean"
				or (pet.blessed ~= nil and type(pet.blessed) ~= "boolean")
				or (pet.locked ~= nil and type(pet.locked) ~= "boolean")
				or (pet.favorite ~= nil and type(pet.favorite) ~= "boolean")
				or (pet.variant ~= nil and not int(pet.variant, 1, 7))
				or (pet.size ~= nil and not int(pet.size, 75, 210))
			then
				return false
			end
		end
		return true
	end
	function R.credit(p, n)
		p.nectar = math.min(1e9, p.nectar + n)
	end
	-- Store five two-second instalments per 10s rate in units of 1/500 nectar.
	function R.pulse(p)
		local total = (p.payroll or 0) + math.round(C.income(p) * 100)
		p.payroll = total % 500
		local paid = math.floor(total / 500)
		R.credit(p, paid)
		return paid
	end
	local function add(p, id)
		local k = tostring(id)
		if p.pets[k] then
			p.pets[k].bonds += 1
		else
			p.pets[k] = { stage = 1, bonds = 1, aura = false }
			if C.count(p) == 1 then
				p.slots["1"] = id
			end
		end
		if p.equip == 0 then
			p.equip = id
		end
	end
	function R.collect(p, i)
		local pet = p.pets["2"]
		if not pet or p.equip ~= 2 then
			return false, "Equip Mossy Bushfox to follow the lights"
		end
		if p.trail == 3 then
			return false, "Trail complete • Fleet recharges faster"
		end
		if (p.trail or 0) + 1 ~= i then
			return false, "Find the lights in order • Roots, Moonwell, Mist"
		end
		p.trail = i
		if i == 3 then
			R.credit(p, 40)
			pet.bonds += 1
			return true, "Fleet +  •  +40 nectar, +1 bond. Race at the den!"
		end
		return true, if i == 1 then "Find the Moonwell among the mushrooms" else "Look behind the waterfall"
	end
	function R.prepare(p)
		p.strength = p.strength or 1
		p.sprint = p.sprint or 0
		p.tempo = p.tempo or 0
		p.sprintXP = p.sprintXP or 0
		p.tempoXP = p.tempoXP or 0
		p.bag = p.bag or {}
		p.slots = p.slots or {}
		if p.payroll == nil then
			-- One-time migration. Preserve both fractional balances.
			local total = (p.bank or 0) * 500 + 5 * ((p.bankRemainder or 0) + (p.yieldRemainder or 0))
			R.credit(p, math.floor(total / 500))
			p.payroll = total % 500
			p.bank, p.bankRemainder, p.yieldRemainder = nil, nil, nil
			if not next(p.slots) and next(p.pets) then
				p.slots["1"] = if p.equip > 0 then p.equip else tonumber((next(p.pets)))
			end
		end
		p.music = p.music or 50
		p.fx = p.fx or 75
		return p
	end
	function R.give(p, id, amount)
		local k = tostring(id)
		p.bag[k] = math.min(999, (p.bag[k] or 0) + amount)
	end
	function R.reward(s, id)
		local p = s.p
		local pet = p.pets[tostring(id)]
		local entry = s.entry
		if entry and not pet.locked then
			if entry.blessed then
				pet.blessed = true
			end
			if not pet.variant or entry.variant > pet.variant then
				pet.variant = entry.variant
			end
			pet.size = math.max(pet.size or (if pet.bonds > 1 then 100 else 0), entry.size)
		end
		s.entry = nil
		s.combo = (s.combo or 0) + 1
		R.give(p, 3, 1)
		if s.combo % 2 == 0 then
			R.give(p, 1, 1)
		end
		if s.combo % 3 == 0 then
			R.give(p, 4, 1)
		end
		if C.realm(id) >= 2 then
			R.give(p, 5, 1)
		end
		if C.realm(id) >= 3 then
			R.give(p, 6, 1)
		end
		local bonus = math.min(4, s.combo - 1) * 2 + math.max(0, C.realm(id) - 1) * 3
		if entry and entry.rescued then
			bonus += 10
		end
		R.credit(p, bonus)
		return bonus
	end
	local function use(p, id)
		if not int(id, 1, #C.bag) then
			return false
		end
		local key = tostring(id)
		local need = if id == 3 then 3 else 1
		if (p.bag[key] or 0) < need then
			return false, "Not enough items"
		end
		if id == 1 then
			R.credit(p, 5)
		elseif id == 3 and (p.bag["2"] or 0) < 3 then
			R.give(p, 2, 1)
		elseif id == 4 and p.strength < 999 then
			p.strength = math.min(999, p.strength + 2)
		else
			return false, "Check the item description"
		end
		p.bag[key] -= need
		return true, ({ "Egg opened • +5 nectar", "", "Training band crafted", "Strength increased" })[id]
	end
	function R.command(p, cmd, id)
		if cmd == "Claim" and int(id, 1, 7) then
			local mask = 2 ^ (id - 1)
			local owned, total = C.completion(p, id)
			if owned ~= total or bit32.band(p.claimed or 0, mask) ~= 0 then
				return false
			end
			local amount = 60 * id
			p.claimed = (p.claimed or 0) + mask
			R.credit(p, amount)
			return true, C.realms[id].name .. " • +" .. amount .. " nectar"
		end
		if cmd == "Sell" then
			if not int(id, 1, #C.bag) or not C.sellPrice[id] then
				return false
			end
			local key = tostring(id)
			local price = C.sellPrice[id]
			if (p.bag[key] or 0) < 1 then
				return false, "None in bag"
			end
			if p.nectar + price > 1e9 then
				return false, "Wallet full"
			end
			p.bag[key] -= 1
			R.credit(p, price)
			return true, C.bag[id][1] .. "  •  +" .. price .. " nectar"
		end
		if cmd == "Use" then
			return use(p, id)
		end
		if cmd == "Music" then
			p.music = (p.music + 25) % 125
			return true
		end
		if cmd == "Effects" then
			p.fx = (p.fx + 25) % 125
			return true
		end
		if cmd == "Reduced" then
			p.reduced = not p.reduced
			return true
		end
		if cmd == "Sound" then
			p.sound = not p.sound
			return true
		end
		if cmd == "Fuse" then
			if p.pets["19"] then
				return false, "Already discovered"
			end
			for _, k in { "2", "7" } do
				if not p.pets[k] or p.pets[k].stage < 2 then
					return false, "Both parents must be Adult"
				end
			end
			if p.nectar < 60 then
				return false, "Need 60 nectar"
			end
			p.nectar -= 60
			add(p, 19)
			return true, "Aurora Jackalope discovered!"
		end
		if cmd == "Buy" and type(id) == "string" and C.price[id] then
			local cost = C.price[id][p[id] + 1]
			if not cost then
				return false, "Fully upgraded"
			end
			if p.nectar < cost then
				return false, "Need " .. cost .. " nectar"
			end
			p.nectar -= cost
			p[id] += 1
			return true, id .. " upgraded"
		end
		if not int(id, 1, #C.species) then
			return false
		end
		local pet = p.pets[tostring(id)]
		if not pet then
			return false, "Discover this species first"
		end
		if cmd == "Favorite" then
			pet.favorite = not pet.favorite
			return true
		end
		if cmd == "Lock" then
			pet.locked = not pet.locked
			return true
		end
		if cmd == "Place" then
			for key, v in p.slots do
				if v == id then
					p.slots[key] = nil
					return true, "Returned to collection"
				end
			end
			for k = 1, math.min(3, 1 + p.Habitat) do
				if not p.slots[tostring(k)] then
					p.slots[tostring(k)] = id
					return true, "In your garden • spot " .. k
				end
			end
			return false, "Recall a pet or upgrade Habitat"
		end
		if cmd == "Equip" then
			p.equip = if p.equip == id then 0 else id
			return true
		elseif cmd == "Evolve" then
			if pet.locked then
				return false, "Unlock this creature to evolve"
			end
			local cost = C.evolution[pet.stage]
			local dust = (p.bag["5"] or 0) >= 2
			if cost and dust then
				cost -= 10
			end
			if not cost then
				return false, "Already Ascended"
			end
			if pet.stage == 2 and pet.bonds < 2 and id ~= 19 then
				return false, "Rescue this species twice first"
			end
			if p.nectar < cost then
				return false, "Need " .. cost .. " nectar"
			end
			p.nectar -= cost
			if dust then
				p.bag["5"] -= 2
			end
			pet.stage += 1
			return true, C.species[id][1] .. " • " .. C.stages[pet.stage]
		elseif cmd == "Aura" and pet.bonds >= 3 then
			pet.aura = not pet.aura
			return true
		end
		return false
	end
	function R.claim(p, id, now, ready)
		if not int(id, 1, #C.species) or id == 19 then
			return false
		end
		if now < (ready[id] or 0) then
			return false, "Nest is regrowing"
		end
		local realm = C.realms[C.realm(id)]
		if C.count(p) < realm.need then
			return false, "Discover " .. realm.need .. " species first"
		end
		ready[id] = now + 12
		return true
	end
	function R.hatch(p, id)
		local fresh = not p.pets[tostring(id)]
		local gain = if fresh then 15 else 6
		add(p, id)
		p.catches += 1
		R.credit(p, gain)
		local earned = ""
		if fresh and C.realm(id) <= 7 then
			local have, goal = C.completion(p, C.realm(id))
			if have == goal then
				earned = " • Plot crest unlocked!"
			end
		end
		return (if fresh then "Saved " else "Bond +1 • ") .. C.species[id][1] .. "  +" .. gain .. earned
	end
	function R.award(p, cycle)
		if p.titan >= cycle then
			return false
		end
		p.titan = cycle
		R.credit(p, 30)
		return true
	end
	return R
end
