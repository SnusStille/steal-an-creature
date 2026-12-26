-- Local +Z points toward the promenade. All station names are anchored to
-- their fascias, so the open sightline never fills with distant billboards.
local r = require("@lune/roblox")
local F, V, E = r.CFrame, r.Vector3.new, r.Enum
local at = F.new
return function(hub, nodes, obj, part, round, oval, beam, prompt)
	local deep, ink, cream, brass, aqua = "263F65", "132A42", "FFF2CF", "FFB632", "38F9FF"
	local walnut, honey = "78432C", "CD8044"
	local stalls = obj(hub, "Folder", "Market Walk")
	local function obstacle(parent, cf, size)
		local wall = part(parent, "Fixture", size, cf, deep, "SmoothPlastic", true)
		wall.Transparency = 1
		wall.CastShadow = false
	end
	local function sign(parent, cf, caption, c, w)
		local plate = part(parent, "Fascia", V(w, 2.4, 0.48), cf, ink, "SmoothPlastic")
		local face = obj(plate, "SurfaceGui", "Face")
		face.Face = E.NormalId.Back
		face.LightInfluence = 0
		face.CanvasSize = r.Vector2.new(500, 140)
		local title = obj(face, "TextLabel", "Service")
		title.BackgroundTransparency = 1
		title.Size = r.UDim2.fromScale(1, 1)
		title.FontFace = r.Font.fromName("FredokaOne")
		title.TextColor3 = r.Color3.fromHex(c)
		title.TextSize = 114
		title.Text = caption
		for _, s in { -1, 1 } do
			part(parent, "Bracket", V(0.25, 2.47, 0.53), cf * at(s * w * 0.5, 0, 0), brass, "Metal")
			oval(parent, "Rivet", V(0.23, 0.23, 0.17), cf * at(s * (w * 0.5 - 0.48), 0, 0.26), cream, "Neon")
		end
	end
	local function station(key, caption, z, accent)
		local g = obj(stalls, "Folder", caption)
		local f = at(27.5, 0, z) * F.Angles(0, -math.pi / 2, 0)
		local root = part(nodes, key, V(1, 1, 1), f * at(0, 2.55, 5), ink)
		root.Transparency = 1
		prompt(root, caption, "")
		root.Interact.HoldDuration = 0.08
		root.Interact.MaxActivationDistance = 7
		round(g, "Paving", 14.75, 0.24, f * at(0, 0.27, 0), "F3E2B8", "Sandstone")
		round(g, "Approach", 7, 0.1, f * at(0, 0.29, 5.75), accent, "Neon")
		round(g, "Step", 6.4, 0.1, f * at(0, 0.35, 5.75), "FDF4D9", "Sandstone")
		return g, f, root
	end
	for _, spec in { { "Market", "Shop", -18, "76E947" }, { "Sell", "Sell", -2, "FF513C" } } do
		local id, title, z, c = table.unpack(spec)
		local g, f = station(id, title, z, c)
		obstacle(g, f * at(0, 3.8, 0), V(9.8, 7.6, 6))
		local function box(n, x, y, b, w, h, d, color, mat, roll)
			return part(g, n, V(w, h, d), f * at(x, y, b) * F.Angles(roll or 0, 0, 0), color, mat or "Wood")
		end
		for i = -4, 4 do
			box("Floor plank", i * 1.14, 0.55, 0, 1.08, 0.44, 6.6, honey)
			box("Counter slat", i * 0.98, 2, 2, 0.94, 2.44, 1.14, if i % 2 == 0 then honey else "BA6735")
			local stripe = if i % 2 == 0 then c else cream
			for _, s in { -1, 1 } do
				box("Canvas", i * 1.29, 7.53, 2.03 * s, 1.29, 0.35, 4.59, stripe, "Fabric", s * 0.43)
			end
			box("Valance", i * 1.29, 6.25, 4.05, 1.28, 0.8, 0.36, stripe, "Fabric")
			round(
				g,
				"Scallop",
				1.28,
				0.36,
				f * at(i * 1.29, 5.92, 4.05) * F.Angles(math.pi / 2, 0, 0),
				stripe,
				"Fabric"
			)
		end
		box("Ridge", 0, 8.52, 0, 12.25, 0.39, 0.45, walnut)
		box("Worktop", 0, 3.33, 2, 10.4, 0.42, 2.4, "F6B96D")
		box("Braid", 0, 2.85, 2.62, 9, 0.24, 0.22, walnut)
		box("Footing", 0, 0.92, 2.62, 9, 0.3, 0.22, walnut)
		for _, s in { -1, 1 } do
			for _, d in { -1, 1 } do
				box("Oak post", s * 4.58, 3.8, d * 2.4, 0.6, 6.44, 0.68, walnut)
				box("Collar", s * 4.58, 1.14, d * 2.4, 0.77, 0.71, 0.81, brass, "Metal")
			end
			beam(g, "Knee brace", f * V(s * 4.6, 4.64, 2.5), f * V(s * 2.79, 6.76, 2.5), 0.44, honey, "Wood")
			box("Sign support", s * 2.74, 8.53, 1.43, 0.34, 2.54, 0.38, walnut)
		end
		sign(g, f * at(0, 9.42, 1.62), string.upper(title), c, 8)
		for j = -1, 1 do
			local color = if j == -1 then "60E8FF" elseif j == 0 then "FFE25C" else "FA7081"
			box("Tray", j * 2.56, 3.78, 1.92, 2.31, 0.45, 1.6, walnut)
			if id == "Sell" then
				for k = 0, 2 do
					part(
						g,
						"Amber ore",
						V(0.76, 0.83, 0.76),
						f * at(j * 2.56 + (k - 1) * 0.55, 4.18 + (k % 2) * 0.34, 2) * F.Angles(0.36, k, 0.65),
						color,
						"SmoothPlastic"
					)
				end
			else
				oval(g, "Bottle", V(1.33, 1.36, 1.32), f * at(j * 2.56, 4.43, 2), color, "SmoothPlastic")
				round(g, "Cork", 0.62, 0.49, f * at(j * 2.56, 5.16, 2), honey, "Wood")
				round(g, "Lip", 0.78, 0.17, f * at(j * 2.56, 4.98, 2), brass, "Metal")
			end
		end
	end
	local g, f, lab = station("DNA Lab", "Fuse", 23, aqua)
	obstacle(g, f * at(0, 5.4, 0), V(10.3, 10.8, 8.5))
	obstacle(g, f * at(-11, 1.08, 0), V(11.9, 2.16, 4.87))
	local function box(n, x, y, z, w, h, d, c, mat)
		return part(g, n, V(w, h, d), f * at(x, y, z), c, mat or "Metal")
	end
	for i, v in
		{
			{ 13, 0.62, 0.75, ink },
			{ 12.3, 0.51, 1.27, deep },
			{ 11.6, 0.19, 1.6, aqua },
			{ 10.85, 0.56, 1.97, deep },
			{ 9.2, 0.43, 2.4, ink },
			{ 8.9, 0.45, 9.22, ink },
			{ 9.4, 0.3, 9.58, aqua },
			{ 9, 0.65, 9.98, deep },
			{ 7, 0.89, 10.68, cream },
			{ 5.6, 0.5, 11.38, ink },
		}
	do
		round(g, "Reactor band", v[1], v[2], f * at(0, v[3], 0), v[4], if v[4] == aqua then "Neon" else "Metal")
	end
	local tank = round(g, "Glass bell", 8.06, 6.67, f * at(0, 5.82, 0), "5CDCF7", "Glass")
	tank.Transparency = 0.81
	tank.CastShadow = false
	for _, s in { -1, 1 } do
		local prev = f * V(2.6 * s, 10, 0)
		for _, point in { { 5, 10 }, { 6.52, 8.5 }, { 6.52, 3.3 }, { 5.33, 2.16 } } do
			local target = f * V(s * point[1], point[2], 0)
			beam(g, "Feed pipe", prev, target, 0.93, deep, "Metal")
			oval(g, "Elbow", V(1.1, 1.1, 1.1), F.new(target), ink, "Metal")
			prev = target
		end
		for i = 0, 2 do
			box("Cell", s * 6.53, 4.25 + i * 1.14, 0.5, 0.75, 0.73, 0.11, if i == 2 then brass else aqua, "Neon")
		end
		box("Pillar", s * 3.48, 5.8, 2, 0.79, 6.77, 0.84, deep)
		box("Arc", s * 3.48, 5.9, 2.45, 0.22, 5.68, 0.22, aqua, "Neon")
	end
	sign(g, f * at(0, 11.03, 3.55), "FUSE", aqua, 8.66)
	-- Client moves these anchored, non-queryable parts relative to their rest transforms.
	local function motor(o, kind, index)
		o.Parent = lab
		o:SetAttribute("Motion", kind)
		o:SetAttribute("Phase", index)
		return o
	end
	local core = motor(oval(g, "Hybrid", V(3.55, 4.43, 3.55), f * at(0, 5.72, 0), "FFF1BE", "SmoothPlastic"), "Core", 0)
	local glow = obj(core, "PointLight", "Pulse")
	glow.Color = r.Color3.fromHex(aqua)
	glow.Range = 12
	glow.Brightness = 1.3
	for i = 0, 5 do
		local a = i * math.pi / 3
		local frame = f * F.Angles(0, a, 0) * at(0, 5.73 + math.sin(2 * a) * 0.69, 1.68)
		motor(oval(g, "Opal", V(0.91, 1, 0.21), frame, if i % 2 == 0 then "9E78FC" else aqua, "Neon"), "Core", 0)
	end
	for i = 0, 13 do
		local frame = f * F.Angles(0, i * 0.87, 0) * at(0, 3.1 + i * 0.397, 2.72)
		motor(
			part(
				g,
				"Ion",
				V(0.42, 0.42, 0.42),
				frame * F.Angles(0.6, 0.7, 0.5),
				if i % 2 == 0 then aqua else "FC81FF",
				"Neon"
			),
			"Orbit",
			0
		)
	end
	-- Side feeder is separate from the avatar path and from collectible rescue eggs.
	box("Carrier bed", -10.7, 1.47, 0, 12.4, 1.3, 4.8, ink)
	for _, s in { -1, 1 } do
		box("Guard", -10.7, 2.15, s * 2.24, 12.8, 0.58, 0.41, deep)
		box("Pinstripe", -10.7, 2.43, s * 2.24, 12.8, 0.095, 0.43, aqua, "Neon")
		for j = 0, 4 do
			box("Bearing", -5.73 - j * 2.46, 1.62, s * 2.48, 0.57, 0.53, 0.18, brass)
		end
	end
	for j = 0, 13 do
		motor(box("Tread", -16.53 + 0.88 * j, 2.14, 0, 0.79, 0.18, 4, "5B7599"), "Belt", j)
	end
	for j = 0, 2 do
		local frame = f * at(-15.4 + j * 3.72, 2.28, 0)
		motor(round(g, "Cup", 2.5, 0.4, frame, deep, "Metal"), "Load", j)
		motor(round(g, "Sash", 2.49, 0.14, frame * at(0, 0.17, 0), brass, "Neon"), "Load", j)
		motor(
			oval(g, "Sample", V(1.83, 2.47, 1.83), frame * at(0, 1.11, 0), ({ "FF9870", "A084FF", "6DF4CC" })[j + 1]),
			"Load",
			j
		)
		for k = 0, 2 do
			motor(
				oval(g, "Pip", V(0.36, 0.43, 0.36), frame * F.Angles(0, k * 2.094, 0) * at(0, 1.44, 0.79), cream),
				"Load",
				j
			)
		end
	end
	for _, x in { -16.4, -5.47 } do
		box("Scanner", x, 5.48, 0, 1.18, 0.75, 5.96, deep)
		box("Reader", x, 5.06, 0, 0.71, 0.15, 4.9, "FC84FF", "Neon")
		for _, s in { -1, 1 } do
			box("Arm", x, 2.89, 2.61 * s, 1.1, 5.6, 0.66, deep)
		end
	end
end
