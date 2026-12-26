-- Swept branches terminate in overlapping leaf fans. Only the high boughs
-- move in the wind. A single trunk can carry two very different crowns.
local r = require("@lune/roblox")
local F, V = r.CFrame, r.Vector3.new
local at, rot = F.new, F.Angles
local function yaw(a)
	return rot(0, math.rad(a), 0)
end
return function(obj, part, round, oval, beam)
	local function fan(parent, cf, size, c)
		for _, sign in { -1, 1 } do
			part(
				parent,
				"Blade",
				V(0.19, 0.62, 2.4) * size,
				cf * rot(0, 0, sign * math.pi * 0.5),
				c,
				"SmoothPlastic",
				false,
				"WedgePart"
			)
		end
	end
	local shades = {
		{ "0D5849", "178458", "46AC4C", "92D943", "D2ED67" },
		{ "0E4D46", "19746A", "26A470", "5CCD63", "C7F753" },
		{ "2F5F35", "52852E", "87B834", "B6DF36", "F2EC58" },
		{ "843653", "C73F66", "F3637E", "FF9C87", "FFCE9B" },
	}
	local function tree(g, m, s, jungle, blossom)
		local pos = m.Position
		local seed = math.floor(math.abs(pos.X * 73 + pos.Z * 47 + pos.Y * 3))
		local colors = shades[if blossom then 4 elseif jungle then 2 else 1 + seed % 3]
		local far = g.Name == "Promenade"
		m *= yaw(seed % 360)
		s *= 0.92 + (seed % 7) * 0.035
		local bend = if seed % 2 == 0 then -1 else 1
		local trunk = "67422D"
		local function v(x, y, z)
			return m * (V(x, y, z) * s)
		end
		local function limb(a, b, w, c)
			local p = part(
				g,
				"Heartwood branch",
				V((a - b).Magnitude + 0.36 * s, w * s, w * s),
				F.lookAt((a + b) * 0.5, b) * rot(0, math.pi * 0.5, 0),
				c,
				"Wood"
			)
			p.Shape = r.Enum.PartType.Cylinder
		end
		local ankle, hip, fork = v(0, -0.52, 0), v(bend * 0.72, 4, 0.34), v(-0.35, 8.24, -0.35)
		limb(ankle, hip, 3.3, trunk)
		limb(hip, fork, 2.56, "774628")
		if not far then
			for i = 1, 5 do
				local root = m * yaw(i * 72)
				limb(root * (V(0, 2.7, 0.1) * s), root * (V(0, 0.1, 3.6) * s), 1.19, trunk)
				oval(g, "Moss blanket", V(2.89, 1.22, 3.86) * s, root * at(0, 0.45 * s, 2.08 * s), colors[2], "Grass")
			end
			for i = 1, 3 do
				local cap = m * yaw(i * 26) * at(0.3 * s, (1.8 + i * 0.68) * s, 1.48 * s)
				round(g, "Shelf mushroom", s * (1.9 - 0.24 * i), 0.32 * s, cap, "EC7D31", "SmoothPlastic")
				round(g, "Gill", s * (1.72 - 0.24 * i), 0.17 * s, cap * at(0, -0.18 * s, 0), "FFE0A6")
			end
		end
		local cluster = obj(g, "Model", "Wind crown")
		cluster.ModelStreamingMode = r.Enum.ModelStreamingMode.Atomic
		local count = if far then 3 elseif blossom then 7 else 4
		for j = 1, count do
			local top = j == count
			local h = if top then 15.4 else 8.86 + (j % 3) * 1.78 + (seed % 5) * 0.24
			local width = if top then 11 else 7.5 + (seed * j % 4) * 0.68
			local a = m * yaw(j * 137 + (seed % 53))
			local d = if top then 0.62 else 4.1 + (j % 2)
			local f = a * at(-0.52 * s, h * s, d * s) * rot(-0.19, 0, bend * 0.12)
			local elbow = a * (V(0.22, h - 2.37, d * 0.72) * s)
			limb(if j == 1 then hip else fork, elbow, if top then 1.94 else 1.34, trunk)
			limb(elbow, f.Position, 1.08, "8B5331")
			local tone = if top then 3 else 1 + j % 2
			local crown = oval(cluster, "Canopy", V(width, 4.52, width * 0.81) * s, f, colors[tone], "Grass")
			if top then
				cluster.PrimaryPart = crown
			end
			for k = 1, (if far then 2 else 4) do
				local fr = f * yaw(k * 91 + j * 15) * at(0, 1.34 * s, width * 0.21 * s)
				oval(
					cluster,
					"Ruffled leaf",
					V(width * 0.63, 3.59, width * 0.53) * s,
					fr * rot(0.12, 0, k * 0.074),
					colors[tone + (k % 2)],
					"Grass"
				)
				if not far and (k == 2 or k == 4) then
					fan(
						cluster,
						fr * at(0, 0.22 * s, width * 0.27 * s) * rot(-0.28, math.pi, 0.12),
						1.72 * s,
						colors[tone + 1]
					)
				end
			end
			if not far then
				local tip = f * at(0, 2.73 * s, 0)
				for k = 1, 3 do
					fan(
						cluster,
						tip * yaw(k * 121) * rot(0.52, 0, 0) * at(0, 0, -1.13 * s),
						1.53 * s,
						colors[4 + k % 2]
					)
				end
				local length = (if jungle then 5.7 else 2.45) + j % 3
				if blossom or jungle or j == 2 then
					local root = f * at(0, -0.95 * s, 1.17 * s)
					beam(cluster, "Tendril", root.Position, root * V(0, -length * s, 0), 0.126 * s, "41692C", "Grass")
					for n = 1, 3 do
						fan(
							cluster,
							root
								* at(0, -n * length * s * 0.21, 0)
								* yaw(n * 149)
								* rot(-0.94, 0, 0)
								* at(0, 0, -0.42 * s),
							0.62 * s,
							colors[3]
						)
					end
					oval(
						cluster,
						"Honey lantern",
						V(0.78, 1.18, 0.78) * s,
						root * at(0, -length * s, 0),
						if jungle then "68FFDF" else "FFF27C",
						"Neon"
					)
				end
			end
		end
		cluster:AddTag("WindTree")
	end
	return tree
end
