-- All motion here uses observed server time and positions. Guardians fly above
-- obstacles, pursuing along the shortest straight route; no ground navmesh.
return function(C, R)
	local X = {}
	function X.join(p, now)
		return { p = p, boost = 0, charge = 0, tokens = 8, seals = { 0, 0, 0 }, last = now, blocked = 0 }
	end
	function X.limit(s, now)
		s.tokens = math.min(8, s.tokens + math.max(0, now - s.last) * 4)
		s.last = now
		if s.tokens < 1 then
			return false
		end
		s.tokens -= 1
		return true
	end
	function X.speed(s, t)
		return C.speed(s.p) + (if t < s.boost then 13 else 0)
	end
	function X.dash(s, t)
		if s.charge > t or t < s.blocked then
			return false
		end
		s.charge = t + 6 - C.power(s.p, "Gust") - (if s.p.trail == 3 and s.p.equip == 2 then 1 else 0)
		s.boost = t + 1.1
		return true
	end
	-- A teammate can distract the pursuer once per run by dashing alongside.
	function X.assist(helper, runner, t)
		if helper == runner or helper.run or not runner.run or runner.run.assisted then
			return false
		end
		if not runner.pos or not helper.pos or (helper.pos - runner.pos).Magnitude > 14 then
			return false
		end
		runner.run.assisted = true
		runner.run.grace = math.max(t, runner.run.grace) + 1.4
		return true
	end
	function X.reset(s, origin, now)
		s.run = nil
		s.pos = origin
		s.observed = now
		s.slack = 6
		s.blocked = now + 0.65
	end
	function X.observe(s, pos, t)
		local dt = math.clamp(t - s.observed, 0, 1.5)
		local boosted = math.clamp(s.boost - s.observed, 0, dt)
		local distance = (pos - s.pos).Magnitude
		-- A small burst buffer absorbs network batching. Idle time cannot
		-- accumulate enough allowance to jump between islands.
		local budget = math.min(9, s.slack) + (C.speed(s.p) + 2) * dt + 13 * boosted
		if not (distance <= budget) then
			return false
		end
		s.slack = math.min(9, budget - distance)
		s.observed = t
		s.pos = pos
		return true
	end
	function X.attune(s, realm, k, point, t)
		if s.run or t < s.blocked or (s.pos - point).Magnitude > 10 then
			return false
		end
		if C.count(s.p) < C.realms[realm].need then
			return false, "Discover more species first"
		end
		if k ~= s.seals[realm] + 1 then
			return false,
				if s.seals[realm] == 0
					then "Find the Moon seal first"
					elseif s.seals[realm] == 1 then "Next: Sun seal"
					else "Seals complete"
		end
		s.seals[realm] = k
		return true, if k == 1 then "Moon attuned • find the Sun" else "Final nest unlocked for this visit"
	end
	function X.refill(s, point, t)
		if s.run and not s.run.refilled and (s.pos - point).Magnitude < 4 then
			s.run.refilled = true
			s.charge = t
			return true
		end
		return false
	end
	function X.take(s, id, nest, t, ready)
		if s.run or t < s.blocked or (s.pos - nest).Magnitude > 10 then
			return false
		end
		if C.sealed(id) and s.seals[C.realm(id)] ~= 2 then
			return false, "Attune Moon then Sun in this biome"
		end
		local ok, msg = R.claim(s.p, id, t, ready)
		if not ok then
			return false, msg
		end
		local realm = C.realms[C.realm(id)]
		s.run = {
			id = id,
			started = t,
			guard = nest + nest.Unit * 15,
			grace = t + 0.95,
			shield = C.power(s.p, "Shell"),
			repel = C.repel(s.p),
			outward = nest.Unit,
			speed = realm.speed,
			earliest = t + (nest.Magnitude - C.hatchRadius - 10) / math.max(35, C.speed(s.p) + 13),
		}
		return true, "Get the egg to safety!"
	end
	function X.step(s, t, dt)
		local r = s.run
		if not r then
			return
		end
		if (s.pos.Magnitude <= C.hatchRadius and t >= r.earliest) or r.evacuated then
			s.run = nil
			return "hatch", R.hatch(s.p, r.id), r.id
		end
		if t - r.started > 35 then
			s.run = nil
			return "lost", "Time up • the egg returned home"
		end
		if t < r.grace then
			return
		end
		local delta = s.pos - r.guard
		local speed = r.speed + math.min(8, (t - r.started) * 0.72)
		local step = math.min(delta.Magnitude, speed * math.min(dt, 0.35))
		if delta.Magnitude > 0 then
			r.guard += delta.Unit * step
		end
		if (s.pos - r.guard).Magnitude <= 3.5 then
			if r.shield > 0 then
				r.grace = t + r.shield
				r.shield = 0
				if r.repel > 0 then
					local away = r.guard - s.pos
					local direction = if away.Magnitude > 0.01 then away.Unit else r.outward
					r.guard += direction * r.repel
					return "shield", "Shell blocked the fire!  •  " .. r.repel .. " studs back"
				end
				return "shield", "Shell blocked the fire!"
			end
			s.run = nil
			return "lost", "Rescue interrupted • try again"
		end
		return nil
	end
	return X
end
