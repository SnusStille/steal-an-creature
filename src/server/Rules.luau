-- Pure, non-yielding transactions. No remote may supply a price or a reward.
return function(C)
	local R = {}
	function R.new()
		return {
			version = 1,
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
			then
				return false
			end
		end
		return true
	end
	function R.credit(p, n)
		p.nectar = math.min(1e9, p.nectar + n)
	end
	local function add(p, id)
		local k = tostring(id)
		if p.pets[k] then
			p.pets[k].bonds += 1
		else
			p.pets[k] = { stage = 1, bonds = 1, aura = false }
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
	function R.command(p, cmd, id)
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
		if cmd == "Equip" then
			p.equip = if p.equip == id then 0 else id
			return true
		elseif cmd == "Evolve" then
			local cost = C.evolution[pet.stage]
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
			pet.stage += 1
			return true, C.species[id][1] .. " • " .. C.stages[pet.stage]
		elseif cmd == "Aura" and pet.bonds >= 3 then
			pet.aura = not pet.aura
			return true
		end
		return false
	end
	function R.claim(p, id, now, ready)
		if not int(id, 1, 18) then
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
		return (if fresh then "Hatched " else "Bond +1 • ") .. C.species[id][1] .. "  +" .. gain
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
