-- Stateless server-time paths keep the 3D actor and its low-memory portrait
-- together. The three spots start two arcs apart on the same meandering trail.
local tau = 2 * math.pi
local function waypoint(n, plot)
	n = n % 42
	local angle = n * tau / 6 + plot * 1.72 + 0.16 * math.sin(n * tau / 7)
	local radius = 9.18 + 1.47 * math.sin(n * tau / 7 + plot) + 0.85 * math.cos(2 * n * tau / 3)
	return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end
local function rests(n)
	return n % 7 == 0 or n % 7 == 4
end
local function path(n, plot, u)
	local a, b, c, d = waypoint(n - 1, plot), waypoint(n, plot), waypoint(n + 1, plot), waypoint(n + 2, plot)
	local v0 = (c - a) * 0.5
	local v1 = (d - b) * 0.5
	local q = (c - b) * 3 - 2 * v0 - v1
	local r = (b - c) * 2 + v0 + v1
	return b + u * (v0 + u * (q + u * r)), v0 + u * (2 * q + 3 * u * r)
end
return function(t, center, plot, slot, reduced)
	local span = 1.86 + plot * 0.047
	local progress = (if reduced then 0.4 else t / span) + plot * 3.23 + (slot - 1) * 2
	local n = math.floor(progress)
	local u = progress - n
	local rate = 1
	if rests(n) then
		-- Look around, then take off with an eased burst of speed.
		u = math.max(0, (u - 0.32) / 0.68)
		rate = (4 * u - 3 * u * u) / 0.68
		u = u * u * (2 - u)
	elseif rests(n + 1) then
		rate = 1 + 2 * u - 3 * u * u
		u = u + u * u * (1 - u)
	elseif n % 7 == 2 then
		rate = 1 - 0.61 * math.cos(tau * u)
		u = u - 0.61 * math.sin(tau * u) / tau
	end
	local point, tangent = path(n, plot, u)
	-- Offset individual lanes without changing the shared order around the meadow.
	local variation = if reduced then 0 else 0.052 * math.sin(t * 0.92 + slot * 2.7 + plot)
	point *= 1 + variation
	local foot = center + point
	local speed = if reduced then 0 else tangent.Magnitude * rate / span
	local look = if reduced then -point else tangent
	local root = CFrame.lookAt(foot, foot + look)
	if speed < 0.35 and not reduced then
		root *= CFrame.Angles(0, 0.39 * math.sin((progress - n) * tau / 0.32), 0)
	end
	local clip = if speed < 0.35 then "Idle" elseif speed > 8 then "Run" else "Walk"
	local hop = if reduced
		then 0
		else math.abs(math.sin(t * (if clip == "Run" then 11 else 7) + slot)) * math.min(speed * 0.034, 0.29)
	return root, clip, speed, hop
end
