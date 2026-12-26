-- Individual painted paddocks with an eleven stud entrance towards the path.
local r = require("@lune/roblox")
local F, V = r.CFrame, r.Vector3.new
local at, rot = F.new, F.Angles
local palette = {
	{ "0089BC", "47E5FB", "CBF9FF" },
	{ "A6501E", "F49B30", "FFE181" },
	{ "148F69", "53EA89", "DDF88C" },
	{ "A3293E", "FF6169", "FFF3D6" },
	{ "5846C0", "B981F5", "FFE4FA" },
	{ "154F93", "499BFC", "9FEAFF" },
}
return function(hub, m, id, side, part, beam, round, oval)
	local post, rail, cap = table.unpack(palette[id])
	local function stake(f, gate)
		local h = if gate then 4.55 else 3.05
		part(hub, "Fence post", V(0.88, h, 0.88), f * at(0, 0.68 + h * 0.5, 0), post, "Wood")
		part(hub, "Painted cap", V(1.05, 0.44, 1.05), f * at(0, 0.72 + h, 0), cap, "SmoothPlastic")
		if gate then
			part(hub, "Ribbon", V(1.02, 0.37, 1.02), f * at(0, 4.31, 0), rail, "Wood")
			oval(hub, "Gate lantern", V(1.23, 1.61, 1.23), f * at(0, 6.12, 0), "FFFBCF", "Neon")
			round(hub, "Finial", 1.01, 0.31, f * at(0, 6.89, 0), post)
		end
	end
	local function panel(f, w)
		part(hub, "Painted rail", V(w, 0.55, 0.49), f * at(w * 0.5, 3.09, 0), rail, "Wood")
		for i = 0, 1 do
			beam(
				hub,
				"Cross rail",
				f * V(0, 0.98 + 2.01 * i, 0.07 * i),
				f * V(w, 2.99 - 2.01 * i, 0.07 * i),
				0.358,
				rail,
				"Wood"
			)
		end
	end
	for _, d in { -1, 1 } do
		local run = m * at(0, 0, d * 18.6)
		for j = -2, 2 do
			local pole = run * at(j * 9.15, 0, 0)
			stake(pole)
			if j < 2 then
				panel(pole, 9.15)
			end
		end
		local short = m * at(-side * 18.3, 0, d * 18.6) * rot(0, d * math.pi * 0.5, 0)
		panel(short, 6.5)
		stake(short * at(6.5, 0, 0))
		panel(short * at(6.5, 0, 0), 6.5)
		stake(short * at(13, 0, 0), true)
		local bush = m * at(side * 15.46, 0, d * 15.7)
		for j = 0, 2 do
			local sprig = bush * rot(0, j * 2.094, 0) * at(0, 1.24, 1.09)
			oval(
				hub,
				"Sorrel",
				V(2.4, 1.86, 3.46),
				sprig * rot(0.35, 0, 0),
				if j == 1 then "31A153" else "6EC53B",
				"Grass"
			)
			oval(hub, "Honeysuckle", V(0.87, 0.86, 0.87), sprig * at(0, 1.1, -0.28), if j == 0 then "FFE86D" else cap)
		end
	end
	local back = m * at(side * 18.3, 0, 18.6) * rot(0, math.pi * 0.5, 0)
	for k = 0, 3 do
		local pole = back * at(9.3 * k, 0, 0)
		if k > 0 then
			stake(pole)
		end
		panel(pole, 9.3)
	end
	-- Low corner plantings frame the meadow without intruding on the paths.
	for _, d in { -1, 1 } do
		for n = 1, 4 do
			local tuft = m
				* at(-side * (13.9 + 0.9 * math.sin(n * 2)), 0.78, d * (9.4 + 1.87 * n))
				* rot(0, n * 1.92, 0)
			for k = 1, 3 do
				oval(
					hub,
					"Sedge",
					V(0.42, 1.38, 0.79),
					tuft * rot(0, k * 2, 0) * at(0, 0.39, 0.39) * rot(0.68, 0, 0),
					if k == 1 then "398C55" else "71C536",
					"Grass"
				)
			end
			if n % 2 == 1 then
				oval(hub, "Blossom", V(0.9, 0.6, 0.87), tuft * at(0, 1.1, 0), cap)
			end
		end
	end
end
