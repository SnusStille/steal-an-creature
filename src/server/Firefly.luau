-- Runs share landmarks, never clocks or progress. Only positions that have
-- passed Expedition.observe can advance a lap. No times arrive from clients.
return function(C, course)
	local Trial = {}
	function Trial.begin(s, t)
		if s.trial or s.run or t < s.blocked or not s.pos or (s.pos - course[4]).Magnitude > 6 then
			return false
		end
		if s.p.trail ~= 3 or s.p.equip ~= 2 then
			return false, "Complete the three lights and equip Bushfox first"
		end
		s.trial = { start = t + 3, nextPoint = 1 }
		return true, "Stay at the den • run through all 3 lights and back"
	end
	function Trial.step(s, t)
		local race = s.trial
		if not race then
			return
		end
		local elapsed = t - race.start
		if s.p.equip ~= 2 or s.run or elapsed > C.lapLimit or (s.pos - course[4]).Magnitude > 80 then
			s.trial = nil
			return "stop", "Run ended • retry at the den"
		end
		if elapsed < 0 then
			if (s.pos - course[4]).Magnitude > 6 then
				s.trial = nil
				return "stop", "Early start • stay by the fox until GO"
			end
			return
		end
		if (s.pos - course[race.nextPoint]).Magnitude > 5 then
			return
		end
		if race.nextPoint < 4 then
			race.nextPoint += 1
			return "split"
		end
		s.trial = nil
		-- Conservative lower bound even with a full boost, checkpoint radii
		-- and the movement buffer. Ignore impossible times.
		if elapsed < 3 then
			return "stop", "Run ended • retry at the den"
		end
		local score = math.round(elapsed * 10)
		local best = not s.p.firefly or score < s.p.firefly
		if best then
			s.p.firefly = score
		end
		return "finish",
			string.format(
				"%s  •  %.1fs  •  %s",
				C.medal(score),
				score / 10,
				if best then "Personal best!" else "Best " .. string.format("%.1fs", s.p.firefly / 10)
			)
	end
	return Trial
end
