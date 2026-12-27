-- Edge dressing deliberately leaves the central escape lane and nests clear.
local r = require("@lune/roblox")
local F, V = r.CFrame, r.Vector3.new
local at, rot = F.new, F.Angles
local pi = math.pi
return function(g, m, i, c, part, round, oval, beam)
	local function arc(f, radius, n, start, span, width, shade, mat, tag)
		local prev
		for j = 0, n do
			local a = start + span * j / n
			local p = f * V(radius * math.sin(a), radius * math.cos(a), 0)
			if prev then
				local link = beam(g, "Arc", prev, p, width, if j % 3 == 0 then c else shade, mat)
				if tag then
					link:AddTag(tag)
				end
			end
			prev = p
		end
	end
	for _, side in { -1, 1 } do
		for j = -2, 2 do
			-- Clear the approach to both of the forest canopies.
			local offset = if i == 1 and j == 0 then 52 else 35 + ((j * 7 + side) % 5)
			local f = m * at(side * offset, 0, 18 * j + 1) * rot(0, j * 1.41, 0)
			local h = 1.5 + ((j + side) % 3) * 0.65
			if i == 1 or i == 3 then
				for n = 1, 5 do
					local a = f * rot(0.12, 1.26 * n, 0) * at(0, 0.84, 1.45)
					oval(
						g,
						"Fern",
						V(1.47, 0.56, 4.6),
						a * rot(-0.39, 0, 0.25),
						if n % 2 == 0 then "228663" else "9ED44C",
						"Grass"
					)
				end
				for k = 0, 2 do
					local a = f * rot(0, 2.1 * k, 0) * at(0, 0, 1.7)
					local y = h + 2.25 - k
					round(g, "Stem", 0.53, y, a * at(0, y / 2, 0), "FAE5A0", "SmoothPlastic")
					oval(
						g,
						"Lamp gills",
						V(y * 0.93, 0.47, y * 0.93),
						a * at(0, y, 0),
						if i == 1 then "85FFF0" else "FFE583",
						"Neon"
					)
					oval(g, "Cap", V(y, y * 0.46, y), a * at(0, y + 0.42, 0), if i == 1 then "07AF94" else "F16C63")
					for n = 0, 2 do
						oval(
							g,
							"Dew",
							V(0.41, 0.21, 0.41),
							a * rot(0, n * 2.08, 0) * at(0, 0.41 + 0.172 * y + y, 0.32 * y),
							"FAFFE4"
						)
					end
				end
			elseif i == 2 or i == 4 then
				for n = -1, 1 do
					local a = f * at(1.75 * n, 0, 0) * rot(0, 0.488, -n * 0.45)
					local y = h * 2.8 + n
					part(
						g,
						"Blade",
						V(2.48, y, 2.48),
						a * at(0, y * 0.5, 0),
						if i == 2 then "8365D3" else "6ECBE4",
						"Ice"
					)
					part(g, "Crystal point", V(1.81, 1.81, 1.81), a * at(0, y, 0) * rot(0.7, 0.74, 0.68), c, "Neon")
					part(g, "Sliver", V(0.25, y * 0.85, 0.2), a * at(0.96, y * 0.57, 1.23), "BCFFF7", "Neon")
				end
				if i == 4 then
					oval(g, "Snow pillow", V(9, h, 7), f, "E6F9FF", "Snow")
				end
			elseif i == 5 then
				for n = 0, 3 do
					local a = f * rot(0, n * 1.57, 0) * at(0, 0, 2)
					local y = h + n * 0.6
					round(g, "Cinder", 3.9, y, a * at(0, y / 2, 0), "492D3A", "Basalt")
					round(g, "Lava vein", 4, 0.21, a * at(0, y * 0.78, 0), "FF6631", "Neon")
					round(g, "Ember", 3, 0.19, a * at(0, y, 0), "FFC14F", "Neon")
				end
			elseif i == 6 then
				for n = -1, 1 do
					oval(g, "Foam", V(6, 3 + h, 5), f * at(n * 2.72, 1.1 - n * 0.68, 0), "F0FAFF", "SmoothPlastic")
					part(
						g,
						"Feather",
						V(0.72, 4.4, 1.74),
						f * at(n * 1.55, 4 + n * 0.66, 0) * rot(0.18, 0.31, -0.5 * n),
						"FFE07B",
						"Metal",
						false,
						"WedgePart"
					)
				end
			else
				for n = 0, 4 do
					local a = f * rot(0, 1.25 * n, 0) * at(0, 1 + h * n * 0.8, 3.8) * rot(0.6, 0.5, 0.5)
					local shard = part(g, "Orbit", V(1.41, 1.41, 1.41), a, if n % 2 == 0 then c else "64DBFF", "Neon")
					shard:AddTag("SkySpark")
				end
			end
		end
	end
	if i == 2 then
		for j = -1, 1 do
			arc(m * at(0, 0, j * 19) * rot(0, j * 0.18, 0), 18, 14, -pi * 0.5, pi, 2.4, "6753AE", "Ice")
			arc(m * at(0, 0, j * 19) * rot(0, j * 0.18, 0), 16.7, 14, -pi * 0.5, pi, 0.24, "C6FCFF", "Neon")
		end
	elseif i == 3 then
		for _, z in { -19, 23 } do
			part(g, "Lintel", V(31, 2, 4), m * at(0, 12, z), "775044", "Sandstone")
			part(g, "Temple cornice", V(34, 0.78, 5), m * at(0, 13.2, z), "FFB14C", "Metal")
			for j = -4, 4 do
				oval(
					g,
					"Canopy fern",
					V(4.44, 2.1, 5.1),
					m * at(j * 3.48, 14.18, z) * rot(0.2, 0, j * 0.07),
					"418B42",
					"Grass"
				)
			end
		end
	elseif i == 4 then
		for k = -2, 2 do
			arc(
				m * at(0, 2, -31) * rot(0, k * 0.06, 0),
				27 + k * 0.6,
				18,
				-1.45,
				2.9,
				0.35,
				if k % 2 == 0 then "7EFDFF" else "DDB9FF",
				"Neon"
			)
		end
	elseif i == 5 then
		for _, s in { -1, 1 } do
			local p = m * V(s * 6, 20, -25)
			for k = 1, 12 do
				local q = m * V(s * (6 + k * 2.21), 20 + math.sin(k * pi / 12) * 7 - 1.6 * k, -25 + k * 0.64)
				beam(g, "Magma arc", p, q, 1.67, if k % 3 == 0 then "FF9A32" else "FF522D", "Neon")
				p = q
			end
		end
	elseif i == 6 then
		for j = 0, 3 do
			arc(m * at(0, 0, 39 - j * 22) * rot(0.12, 0, 0), 19, 15, -pi * 0.5, pi, 0.93, "FFD77E", "Metal")
		end
	elseif i == 7 then
		for j = -1, 1 do
			arc(
				m * at(0, 22, -25) * rot(0.95, j * 0.66, 0),
				19,
				34,
				0,
				2 * pi,
				0.37,
				if j < 0 then "5EE9FD" else "D185FF",
				"Neon"
			)
		end
	end
end
