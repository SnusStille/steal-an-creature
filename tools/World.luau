local r = require("@lune/roblox")
local C = require("../src/shared/Catalog")
local V, F, E = r.Vector3.new, r.CFrame, r.Enum
local pi = math.pi
local function at(x, y, z)
	return F.new(x, y, z)
end
local function turn(a)
	return F.Angles(0, math.rad(a), 0)
end
local function obj(parent, class, name)
	local o = r.Instance.new(class)
	o.Name = name
	o.Parent = parent
	return o
end
local function part(parent, name, size, cf, color, material, solid, class)
	local p = obj(parent, class or "Part", name)
	p.Size = size
	p.CFrame = cf
	p.Color = r.Color3.fromHex(color)
	p.Material = E.Material[material or "SmoothPlastic"]
	p.Anchored = true
	p.CanCollide = solid or false
	p.CanTouch = false
	p.CanQuery = p.CanCollide
	p.CastShadow = material ~= "Neon"
	p.TopSurface = E.SurfaceType.Smooth
	p.BottomSurface = E.SurfaceType.Smooth
	return p
end
local function round(g, n, d, h, cf, c, m, solid)
	local p = part(g, n, V(h, d, d), cf * F.Angles(0, 0, pi / 2), c, m, solid)
	p.Shape = E.PartType.Cylinder
	return p
end
local function oval(g, n, size, cf, c, m)
	local p = part(g, n, size, cf, c, m)
	p.Shape = E.PartType.Ball
	return p
end
local function beam(g, name, a, b, w, c, m)
	return part(g, name, V(w, w, (b - a).Magnitude), F.lookAt((a + b) / 2, b), c, m)
end
local function label(p, name, height, color, range)
	local tag = obj(p, "BillboardGui", "Sign")
	tag.Size = r.UDim2.fromOffset(205, 32)
	tag.StudsOffsetWorldSpace = V(0, height, 0)
	tag.MaxDistance = range or 56
	tag.LightInfluence = 0
	local l = obj(tag, "TextLabel", "Title")
	l.Size = r.UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.TextSize = 17
	l.FontFace = r.Font.fromName("GothamSSm", E.FontWeight.Bold)
	l.Text = name
	l.TextColor3 = r.Color3.fromHex(color)
	l.TextStrokeColor3 = r.Color3.fromHex("102637")
	l.TextStrokeTransparency = 0.12
end
local function prompt(p, action, title)
	local q = obj(p, "ProximityPrompt", "Interact")
	q.ActionText = action
	q.ObjectText = title
	q.HoldDuration = 0.22
	q.RequiresLineOfSight = false
	q.MaxActivationDistance = 9
	q.GamepadKeyCode = E.KeyCode.ButtonX
end
local tree = require("./Canopy")(obj, part, round, oval, beam)
local garden = require("./Garden")
local function crystal(g, m, s)
	for k = -1, 1 do
		local h = (if k == 0 then 13 else 8) * s
		local f = m * at(k * 2 * s, 0, 0) * F.Angles(0.1, 0.38, -k * 0.4)
		part(g, "Prism", V(3 * s, h, 3 * s), f * at(0, h / 2, 0), if k == 0 then "7096ED" else "946AD3", "Ice")
		part(g, "Tip", V(3 * s, 3 * s, 3 * s), f * at(0, h, 0) * F.Angles(0, 0, pi / 4), "9EEBFF", "Neon")
	end
end
local function lantern(g, m, c)
	round(g, "Bronze", 1, 3, m * at(0, 1.5, 0), "725044", "Wood")
	round(g, "Light", 1.24, 1.35, m * at(0, 3.4, 0), c, "Neon")
	round(g, "Hat", 1.65, 0.32, m * at(0, 4.2, 0), "E9AB53", "Metal")
end
local function nest(g, nodes, m, id, c)
	round(g, "Dais", 8, 0.45, m * at(0, 0.22, 0), "5A453B", "Wood")
	round(g, "Ring", 7.5, 0.18, m * at(0, 0.53, 0), c, "Neon")
	round(g, "Moss", 6.9, 0.26, m * at(0, 0.69, 0), "234847", "Grass")
	for k = 1, 7 do
		oval(
			g,
			"Leaf",
			V(1.7, 0.7, 3),
			m * turn(k * 360 / 7) * at(0, 1, -2.33) * F.Angles(0.46, 0, 0),
			"5DB961",
			"Grass"
		)
	end
	local pet = C.species[id]
	local egg = oval(nodes, "Egg" .. id, V(3.6, 4.7, 3.6), m * at(0, 3.1, 0), pet[4], "SmoothPlastic")
	egg:SetAttribute("Nest", id)
	prompt(egg, "Save", "")
	egg.Interact.KeyboardKeyCode = E.KeyCode.E
	egg.Interact.HoldDuration = 0.15
	for k = 1, 3 do
		local spot =
			oval(nodes, "Spot" .. id .. "_" .. k, V(1, 1.35, 1), m * turn(k * 120) * at(0, 3.48, 1.55), pet[6], "Neon")
		spot:SetAttribute("Spot", id)
	end
end
local function waterfall(g, m, width, depth)
	for k = -2, 2 do
		local w = width / 5
		local h = depth - math.abs(k) * 2
		part(
			g,
			"Fall",
			V(w + 0.06, h, 1.5),
			m * at(k * w, h / 2, 0),
			if k % 2 == 0 then "49CDE7" else "84EAEE",
			"Glass"
		)
		oval(g, "Foam", V(w * 1.6, 1.6, 3), m * at(k * w, 0.5, 1.5), "C0FBFF")
	end
end
local function landmark(g, center, i)
	if i == 1 then
		local m = center * at(-12, 0, -38)
		waterfall(g, m * at(0, 0, 3), 10, 21)
		round(g, "Spring", 17, 0.15, m * at(0, 0.1, 6), "40C7C7", "Glass")
		local base = center * at(16, 0, -38)
		tree(g, base, 1.99, false, true)
		for j, q in { { -21, 8 }, { 14, -17 }, { -32, -9 }, { 30, 3 } } do
			local p = center * at(q[1], 0, q[2])
			round(g, "Patch", 13, 0.09, p, "479852", "Grass")
			for k = 1, 7 do
				local sprig = p * turn(k * 137) * at(0, 0.45, 2 + k * 0.5)
				oval(g, "Fern", V(1.5, 2.4, 4), sprig * F.Angles(-0.35, 0, 0), "8BC94E", "Grass")
				oval(
					g,
					"Floret",
					V(1.2, 1.25, 1.2),
					sprig * at(0, 1.1, -0.8),
					if j % 2 == 0 then "FF9A81" else "FFDE75"
				)
			end
		end
	elseif i == 2 then
		waterfall(g, center * at(-15, 0, -37), 9, 22)
		for _, q in { { -18, 12 }, { 15, -9 }, { -23, -13 }, { 22, 5 } } do
			local m = center * at(q[1], 0, q[2])
			round(g, "Mirror", 13, 0.1, m, "56DEF1", "Glass")
			crystal(g, m, 1.35)
		end
		for k = 1, 6 do
			local p = center * turn(k * 60) * at(0, 29, -32)
			part(g, "Satellite", V(5, 5, 5), p * F.Angles(0.7, 0, 0.7), "CD95FE", "Neon")
		end
	else
		for _, x in { -1, 1 } do
			for _, z in { -19, 3, 23 } do
				local post = center * at(13 * x, 0, z)
				local h = if z == 3 then 13 else 9
				part(g, "Obelisk", V(4, h, 4), post * at(0, h / 2, 0), "916151", "Sandstone")
				for _, j in { 1, h - 1 } do
					part(g, "Filigree", V(4.5, 1, 4.5), post * at(0, j, 0), "FFC265", "Metal")
				end
				part(g, "Sunstone", V(2, 2, 2), post * at(0, h + 1.6, 0) * F.Angles(0.7, 0, 0.7), "FFB64E", "Neon")
				for j = -1, 1 do
					oval(
						g,
						"Bromeliad",
						V(2, 6, 2),
						post * at(2 * j, 2, 2) * F.Angles(0.4, 0, -j * 0.7),
						if j == 0 then "F46457" else "3AAA64",
						"Grass"
					)
				end
			end
		end
		local disc = center * at(0, 32, -45) * F.Angles(pi / 2, 0, 0)
		round(g, "Eclipse", 20, 2, disc, "FFB94D", "Neon")
		round(g, "Shadow", 15, 3, disc, "803C56", "Slate")
		for j = 1, 12 do
			part(g, "Ray", V(2, 2, 5), disc * turn(j * 30) * at(0, 0, -14), "F6AD3E", "Metal")
		end
	end
end
local function grove(hub, g, nodes)
	-- Den, moon gate and a hidden ledge behind the existing cascade.
	local function dais(parent, key, x, z)
		local m = at(x, 0, z)
		round(parent, "Basalt rosette", 7.6, 0.64, m * at(0, 0.29, 0), "375458", "Slate")
		round(parent, "Jade line", 7.38, 0.13, m * at(0, 0.64, 0), "80FFD0", "Neon")
		local top = round(nodes, key, 7.23, 0.5, m * at(0, 0.95, 0), "83B353", "Grass")
		for j = 1, 7 do
			local sprig = m * turn(j * 30 - 120) * at(0, 1.05, -3.3)
			oval(parent, "Sorrel", V(1.15, 0.42, 2), sprig * F.Angles(0.59, 0, 0), "BECE52", "Grass")
		end
		return top
	end
	-- A wing-shaped nest, an arch of living boughs and a split geode.
	-- The open side faces the rescue lane. All ornaments are non-colliding.
	local function sanctuary(key, x, z, tint)
		local pad = dais(g, key, x, z)
		local m = at(x, 0, z)
		local mount = obj(pad, "Attachment", "Canopy")
		mount.CFrame = F.new(pad.CFrame:VectorToObjectSpace(V(0, 5, 4)))
		local glow = obj(mount, "PointLight", "Gleam")
		glow.Color = r.Color3.fromHex(tint)
		glow.Range = 15
		glow.Brightness = 1.86
		for side = -1, 1, 2 do
			for j = 0, 4 do
				local t = j / 4
				local rise = math.sin(t * pi)
				local f = m * at((2.3 + t * 2.7) * side, 0, -4.25 + t * 3.4)
				if key == "Aerie" then
					local spine = f * at(0, 1.35 + rise * 0.91, 0) * F.Angles(0.32, t, -side * (0.29 + t * 0.66))
					oval(
						g,
						"King fern",
						V(1.86, 5 + rise * 2.5, 1.35),
						spine,
						if j % 2 == 0 then "407E38" else "89B83A",
						"Grass"
					)
					oval(g, "Sun vein", V(0.22, 4.87 + rise * 2.5, 0.27), spine * at(0, 0, 0.53), tint, "Neon")
					oval(g, "Nest lining", V(2.35, 0.72, 1.87), f * at(0, 0.72, 0.44), "C67A40", "Wood")
				elseif key == "Crown" then
					local x0 = side * (4.4 - t * t * 3.8)
					local y0 = 1 + t * 10
					local root = V(x0, y0, -4)
					local tip = root + V(side * (2 + t), 2.6, 0.24)
					beam(g, "Antler", m * root, m * tip, 0.56, "9C6637", "Wood")
					beam(
						g,
						"Bough",
						m * V(side * (4.4 - (t - 0.25) ^ 2 * 3.8), y0 - 2.67, -4),
						m * root,
						0.97,
						"592E25",
						"Wood"
					)
					oval(g, "Verdure", V(3.21, 1.9, 1.67), m * F.new(tip), "3C9C55", "Grass")
					part(
						g,
						"Starbud",
						V(0.65, 0.65, 0.65),
						m * F.new(tip) * at(-side, -0.17, 0.77) * F.Angles(0.65, 0, 0.79),
						tint,
						"Neon"
					)
				else
					local h = 2 + rise * 4.85
					local slab = f * at(0, h * 0.36, 0) * F.Angles(0.12, 0.39, -side * (0.05 + t * 0.42))
					part(g, "Jade", V(1.52, h, 1.4), slab, "163E3B", "Slate")
					part(g, "Vein", V(0.26, h, 0.22), slab * at(0, 0, 0.737), tint, "Neon")
					part(
						g,
						"Shard",
						V(1.22, 1.22, 1.22),
						slab * at(0, h * 0.5, 0) * F.Angles(0.72, 0.22, 0.71),
						"15BF88",
						"Glass"
					)
				end
			end
		end
	end
	sanctuary("Aerie", -42, -152, "FFE48D")
	sanctuary("Crown", 41, -152, "B8F9CD")
	sanctuary("Shadowfen", 27, -177, "48FBE0")
	local guide = dais(hub, "Guide", 8, 12)

	prompt(guide, "Track fox", "")
	guide.Interact.MaxActivationDistance = 6
	local pond = dais(g, "FrogPool", 11, -111)
	label(pond, "Sporeling Frog", 5.5, "B3FFF4", 30)
	round(g, "Bioluminescent spring", 12, 0.14, at(11, 0.11, -111), "31DCC4", "Glass")
	for j = 1, 7 do
		local f = at(11, 0, -111) * turn(j * 52) * at(0, 0.27, -5)
		oval(g, "Lily", V(2.5, 0.25, 2.1), f, "8ACB56", "Grass")
		oval(g, "Glowspore", V(0.48, 0.8, 0.48), f * at(0, 0.34, 0), "8BFFDE", "Neon")
	end
	local hollow = dais(g, "Heartwood", 35, -126)
	local fillHeart = obj(hollow, "Attachment", "Heartlight")
	fillHeart.CFrame = F.new(hollow.CFrame:VectorToObjectSpace(V(-3, 6.8, 5.5)))
	local lamp = obj(fillHeart, "PointLight", "Firefly")
	lamp.Color = r.Color3.fromHex("FFE7AC")
	lamp.Brightness = 2.15
	lamp.Range = 17
	local f = at(35, 0, -126)
	for k = -2, 2 do
		local perch = f * turn(29 * k) * at(0, 0, -4.55)
		local h = 2 + 2.6 * (1 - math.abs(k) * 0.46)
		round(g, "Root stela", 2.4, h, perch * at(0, h * 0.5, 0), "6D402B", "Wood")
		round(g, "Tree ring", 2.09, 0.17, perch * at(0, h, 0.0), "D9A15B", "Wood")
		round(g, "Growth ring", 1.56, 0.16, perch * at(0, h + 0.04, 0), "AF7339", "Wood")
		oval(g, "Moss cap", V(1.82, 0.64, 1.56), perch * at(0.4, h, 0.65), "91BA38", "Grass")
	end
	local den = dais(g, "Burrow", -24, -131)
	prompt(den, "Start Firefly Dash", "Bushfox den  •  3 lights required")
	den.Interact.MaxActivationDistance = 6
	den.Interact.HoldDuration = 0.55
	local fill = obj(den, "Attachment", "Glowstone")
	fill.CFrame = F.new(6, -4, 3)
	local key = obj(fill, "PointLight", "Lantern")
	key.Color = r.Color3.fromHex("FFE8B4")
	key.Range = 14
	key.Brightness = 1.65
	local gate = at(-23, 0, -134) * turn(-12)
	for _, s in { -1, 1 } do
		part(g, "Weathered plinth", V(3, 1.7, 3), gate * at(5.3 * s, 0.85, 0), "314847", "Slate")
		for i = 1, 4 do
			local block = gate * at(5.35 * s, 1.02 + i * 1.67, 0) * turn((i % 3) * 4)
			part(g, "Relic", V(2.04, 1.63, 2.4), block, if i % 2 == 1 then "638078" else "54786B", "Rock")
			if i == 3 then
				part(g, "Rune", V(0.72, 0.72, 0.24), block * at(0, 0, 1.25) * F.Angles(0, 0, pi / 4), "62FFD1", "Neon")
			end
		end
	end
	for j = -4, 4 do
		local f = gate * at(0, 7.95, 0) * F.Angles(0, 0, math.rad(j * 20)) * at(0, 5.4, 0)
		part(g, "Arch stone", V(1.81, 2.12, 2.41), f, "4B6766", "Slate")
		oval(g, "Moss cap", V(2.23, 0.8, 2.65), f * at(0, 1.04, 0), "78AB47", "Grass")
		if j == 0 then
			part(
				g,
				"Heart of the grove",
				V(1.7, 1.7, 1.7),
				f * at(0, -2.36, 0) * F.Angles(0.62, 0.17, pi / 4),
				"72FFE0",
				"Neon"
			)
		elseif math.abs(j) < 4 then
			local h = 2 + ((j + 3) * 5) % 4
			local p = f * V(0, 1, 1.29)
			beam(g, "Ivy", p, p - V(0, h, 0), 0.15, "3B8547", "Grass")
			for n = 1, h do
				oval(
					g,
					"Ivy leaf",
					V(0.68, 0.94, 0.18),
					F.new(p - V(0, n, 0)) * F.Angles(0, 0, if n % 2 == 1 then 0.64 else -0.64),
					"68B34B",
					"Grass"
				)
			end
		end
	end
	for i, point in { { -24, -143 }, { 13, -151 }, { -12, -181 } } do
		local m = at(point[1], 0, point[2])
		local mark =
			part(nodes, "Ember" .. i, V(1.37, 1.37, 1.37), m * at(0, 3.8, 0) * F.Angles(0.7, 0, 0.7), "FCD567", "Neon")
		label(mark, ({ "I   •   Roots", "II   •   Moonwell", "III   •   Mist" })[i], 2.7, "FFF7AF", 32)
		prompt(mark, "Collect light", "Bushfox trail  •  " .. i .. " / 3")
		round(g, "Wishing pool", 8, 0.13, m * at(0, 0.09, 0), "35AD98", "Glass")
		round(g, "Pad", 4, 0.21, m * at(0, 0.24, 0), "699A39", "Grass")
		for j = 1, 5 do
			local size = if j == 5 then 2.7 else 0.85 + (i + j) % 3 * 0.46
			local f = m * turn(j * 71) * at(0, 0, -5 - j % 2)
			round(g, "Milkstem", 0.43 * size, 1.26 * size, f * at(0, 0.63 * size, 0), "C2F2AF")
			oval(g, "Gills", V(1.6, 0.33, 1.6) * size, f * at(0, 1.27 * size, 0), "80FFE2", "Neon")
			oval(g, "Jade cap", V(1.86, 0.94, 1.86) * size, f * at(0, 1.55 * size, 0), "139B82")
			for k = 1, 3 do
				oval(
					g,
					"Dew",
					V(0.29, 0.12, 0.27) * size,
					f * turn(120 * k) * at(0, 1.95 * size, 0.38 * size),
					"68FFCF",
					"Neon"
				)
			end
		end
		local light = obj(mark, "PointLight", "Gleam")
		light.Color = r.Color3.fromHex("FFE589")
		light.Range = 11
		light.Brightness = 1.1
	end
end

return function(game)
	-- Frame the station from the landing in Studio. Keep the camera in
	-- Custom mode so ordinary Roblox character controls own it in Play.
	local camera = obj(game.Workspace, "Camera", "Camera")
	camera.CameraType = E.CameraType.Custom
	camera.CFrame = F.lookAt(V(0, 15, 0), V(0, 22, -89))
	camera.Focus = F.new(0, 22, -89)
	camera.FieldOfView = 65
	game.Workspace.CurrentCamera = camera
	local L = game.Lighting
	L.Brightness = 2.3
	L.ClockTime = 14
	L.Ambient = r.Color3.fromHex("8288A8")
	L.OutdoorAmbient = r.Color3.fromHex("99B5CE")
	L.GlobalShadows = true
	local atm = obj(L, "Atmosphere", "Haze")
	atm.Density = 0.245
	atm.Color = r.Color3.fromHex("C5E7F0")
	atm.Decay = r.Color3.fromHex("88A0E2")
	local bloom = obj(L, "BloomEffect", "Glow")
	bloom.Intensity = 0.24
	bloom.Size = 24
	bloom.Threshold = 1.2
	local world = obj(game.Workspace, "Folder", "Bloomwake")
	local nodes = obj(world, "Model", "Nodes")
	nodes.ModelStreamingMode = E.ModelStreamingMode.Persistent
	local hub = obj(world, "Folder", "Sanctuary")
	-- Lantern Station / Biosphere 07. The concourse is at +Z, all labs face -Z.
	local steel, blue, bone, mint, gold = "172F4D", "35638B", "D2E5EF", "5EFFE3", "FFBE43"
	local function block(g, n, x, y, z, w, h, d, c, mat, solid)
		return part(g, n, V(w, h, d), at(x, y, z), c, mat, solid)
	end
	local function structure(p, zone, kind)
		p:SetAttribute("Sector", zone)
		p:SetAttribute("Motion", kind)
		p:AddTag("Breakaway")
		return p
	end
	local function alarm(g, cf, zone)
		local red = part(g, "Beacon", V(2, 1.3, 1.2), cf, "FF5131", "Neon")
		red:AddTag("Beacon")
		local l = obj(red, "PointLight", "Pulse")
		l.Color = r.Color3.fromHex("FF6839")
		l.Range = 15
		l.Brightness = 1.35
		structure(red, zone, "Wall")
	end
	local function burn(base, scale)
		local fire = obj(base, "Fire", "Fuel")
		fire.Size = scale
		fire.Heat = scale * 1.5
		fire.Color = r.Color3.fromHex("FF9232")
		fire.SecondaryColor = r.Color3.fromHex("FF5029")
		local smoke = obj(base, "Smoke", "Soot")
		smoke.Size = scale * 1.25
		smoke.RiseVelocity = 5
		smoke.Opacity = 0.28
		smoke.Color = r.Color3.fromHex("524660")
		base:AddTag("Furnace")
	end
	local function glass(p, alpha)
		p.Transparency = alpha or 0.46
		p.CastShadow = false
		return p
	end
	local function tube(g, cf, c, h, broken, zone)
		for j = 0, 1 do
			local f = cf * at(0, 1 + j * h, 0) * F.Angles(0, 0, if j == 1 and broken then 0.52 else 0)
			local top = round(g, "Insulated collar", 10, 1.8, f, steel, "Metal")
			if j == 1 then
				structure(top, zone, "Wall")
			end
			local strip = round(g, "Seal strip", 10.12, 0.34, f, c, "Neon")
			local lid = round(g, "White ceramic", 8.7, 1.92, f, bone, "Metal")
			if j == 1 then
				structure(lid, zone, "Wall")
				structure(strip, zone, "Wall")
			end
		end
		glass(
			round(
				g,
				"Boroglass",
				8.6,
				if broken then h * 0.48 else h,
				cf * at(0, 1 + (if broken then 0.24 else 0.5) * h, 0),
				c,
				"Glass"
			),
			0.58
		)
		for j = 1, 3 do
			local f = cf * turn(j * 120)
			beam(g, "Piston", f * V(0, 1, -4.32), f * V(0, h, -4.32), 0.58, blue, "Metal")
		end
		if broken then
			for i = 1, 5 do
				local f = cf * turn(i * 68) * at(0, 1, 6) * F.Angles(0.4, i, 0.52)
				glass(part(g, "Glass shard", V(2, 3, 0.4), f, c, "Glass", false, "WedgePart"))
			end
			burn(part(g, "Reactor", V(5, 0.72, 4), cf * at(0, 2, 0), gold, "Neon"), 6)
		else
			part(g, "Specimen", V(3, 3, 3), cf * at(0, h * 0.54, 0) * F.Angles(0.7, 0, 0.7), c, "Neon")
		end
	end
	-- Safe promenade. Collision stays loaded even as the decorative wall bays stream.
	local park = obj(hub, "Folder", "Promenade")
	local hull = obj(world, "Model", "Hull")
	hull.ModelStreamingMode = E.ModelStreamingMode.Persistent
	local function stop(name, x, z, w, d)
		local wall = block(hull, name, x, 25, z, w, 60, d, steel, "Metal", true)
		wall.Transparency = 1
		wall.CastShadow = false
	end
	block(hub, "Research plaza", 0, -2, 4, 196, 4, 188, "7ECB59", "Grass", true)
	stop("South", 0, 97, 196, 2)
	stop("Rear", 0, -873, 124, 3)
	for _, s in { -1, 1 } do
		stop("Edge", s * 97, 4, 2, 188)
		stop("Shoulder", s * 78, -89, 40, 2)
		stop("Lab", s * 60, -481, 2, 786)
	end
	local jade, asphalt, limestone = "43C6AE", "345B71", "DAE8D9"
	-- A glass balustrade with inclined supports and a planted skyline.
	local function boundary(cf, length, count)
		local function run(key, y, h, depth, c, mat)
			return part(park, key, V(length, h, depth), cf * at(0, y, 0), c, mat or "Metal")
		end
		run("Retaining plinth", -0.3, 5, 3.8, steel)
		run("Porcelain sill", 2.4, 0.58, 4, bone)
		glass(run("Observation glass", 6, 7, 0.55, "65BCCA", "Glass"), 0.57)
		run("Top rail", 9.6, 0.64, 1.26, blue)
		run("Light guide", 9.96, 0.14, 1.04, mint, "Neon")
		run("Planter", 1.3, 1.25, 5.3, "2C8360", "Grass")
		local span = length / count
		for i = 0, count do
			local f = cf * at(-length * 0.5 + span * i, 0, 0)
			part(park, "Buttress", V(1.6, 11, 2), f * at(0, 5.2, 0.3) * F.Angles(0.115, 0, 0), bone, "Metal")
			part(park, "Cap", V(2.2, 1.4, 2.7), f * at(0, 10.38, 0.83), steel, "Metal")
			part(park, "Lens", V(1.7, 0.34, 2.72), f * at(0, 10.38, 0.83), mint, "Neon")
			if i == count then
				break
			end
			local mid = f * at(span / 2, 0, 0)
			for k = -1, 1 do
				oval(
					park,
					"Boxwood",
					V(span * 0.47, 2.4 + k * 0.36, 3.8),
					mid * at(k * span * 0.3, 1.55, -1.62),
					if k == 0 then "499F57" else "298364",
					"Grass"
				)
			end
			local ridge = mid * at(0, 0, 17 + (i % 3) * 4)
			local h = 10 + (i * 7) % 17
			round(park, "Outer basalt", span * 1.7, h + 35, ridge * at(0, (h - 35) / 2, 0), "385B66", "Slate")
			round(park, "Moss cap", span * 1.72, 2, ridge * at(0, h, 0), "318267", "Grass")
			tree(park, ridge * at(0, h, 0), 0.78 + 0.22 * (i % 4), false)
		end
	end
	boundary(at(0, 0, 97), 194, 10)
	for _, s in { -1, 1 } do
		boundary(at(97 * s, 0, 4) * turn(s * 90), 186, 10)
		boundary(at(78 * s, 0, -89) * turn(180), 38, 2)
	end
	local function path(cf, length, width, height)
		part(park, "Track", V(width, 0.1, length), cf * at(0, height, 0), asphalt, "Concrete")
		for _, s in { -1, 1 } do
			part(
				park,
				"Shoulder line",
				V(0.26, 0.08, length),
				cf * at(s * (width * 0.5 - 0.48), height + 0.06, 0),
				limestone,
				"SmoothPlastic"
			)
		end
	end
	for _, s in { -1, 1 } do
		path(at(85 * s, 0, 5), 156, 13, 0.025)
		for _, z in { -18, 30 } do
			path(at(59 * s, 0, z) * turn(90), 54, 6.6, 0.065)
		end
		for i = -3, 3 do
			block(park, "Lane", 85 * s, 0.099, 5 + i * 19, 0.32, 0.035, 6, "92D8CB")
		end
		for _, z in { -73, 83 } do
			round(park, "Bend", 13, 0.13, at(s * 85, 0.024, z), asphalt, "Concrete")
			for j = 0, 3 do
				local f = at(s * 85, 0.05, z) * turn(s * j * 22.5 * math.sign(z))
				part(park, "Cat eye", V(0.84, 0.09, 0.43), f * at(0, 0.1, math.sign(z) * 5.92), gold, "Neon")
			end
		end
	end
	for _, z in { -73, 83 } do
		path(at(0, 0, z) * turn(90), 170, 13, 0.04)
	end
	-- Pale avenue between two compact service bays, clear sightline to the lock.
	block(hub, "Avenue", 0, 0.125, 0, 31, 0.1, 177, limestone, "Concrete")
	for _, s in { -1, 1 } do
		block(hub, "Verge", 15.6 * s, 0.16, 0, 1.1, 0.12, 177, jade, "Metal")
		block(hub, "Plaza walk", 26 * s, 0.118, 5, 19, 0.14, 143, "A6DABD", "Concrete")
		for i = 0, 11 do
			block(hub, "Paver seam", s * 10, 0.19, 73 - 13 * i, 10, 0.03, 0.13, "9EBFBA")
		end
		for _, z in { -18, 30 } do
			local f = at(34 * s, 0.2, z)
			round(hub, "Tree well", 6, 0.74, f, steel, "Metal")
			round(hub, "Turf", 5.65, 0.3, f * at(0, 0.39, 0), "48965D", "Grass")
			tree(hub, f * at(0, 0.53, 0), 0.82, false)
		end
	end
	for _, s in { -1, 1 } do
		for i = 1, 3 do
			local id = i + (if s < 0 then 0 else 3)
			local z = 54 - 48 * (i - 1)
			local x = s * 56
			local m = at(x, 0, z)
			block(hub, "Berth", x, 0.24, z, 39, 0.48, 40, steel, "Metal", true)
			block(hub, "Plot trim", x, 0.52, z, 38, 0.14, 39, "C5E989", "SmoothPlastic")
			block(hub, "Garden", x, 0.63, z, 37, 0.15, 38, "8DDC3E", "Grass")
			garden(hub, m, id, s, part, beam, round, oval)
			-- Invisible, persistent slot metadata. Visuals are evaluated locally.
			for k = 1, 3 do
				local anchor = part(
					nodes,
					if k == 1 then "Plot" .. id else "Display" .. id .. "_" .. k,
					V(0.2, 0.2, 0.2),
					m * at(0, 0.745, 0),
					steel
				)
				anchor.Transparency = 1
				anchor.CastShadow = false
				anchor:SetAttribute("Familiar", 0)
				if k == 1 then
					label(anchor, "Vacant", 7.5, "FFF3BB", 42)
				end
			end
			for row = 0, 5 do
				for col = row % 2, 5, 2 do
					part(
						hub,
						"Clover",
						V(6.13, 0.055, 6.31),
						m * at((col - 2.5) * 6.16, 0.71, (row - 2.5) * 6.32),
						"9CE952",
						"Grass"
					)
				end
			end
			for k = 0, 2 do
				oval(
					hub,
					"Stepping stone",
					V(2.4, 0.15, 3.8),
					m * at(-s * (16 - k * 2.7), 0.76, 0.42 * math.sin(2 * k)) * turn(13 * k),
					"F1EDCF",
					"Sandstone"
				)
			end
			-- A lit threshold and a coloured carpet lead directly into each meadow.
			local entrance = m * at(-s * 20, 0, 0) * turn(-90 * s)
			part(hub, "Apron", V(9, 0.14, 5), entrance * at(0, 0.35, 1), "F1EDCF", "Sandstone")
			for _, edge in { -1, 1 } do
				part(hub, "Guide", V(0.22, 0.15, 5), entrance * at(4.12 * edge, 0.39, 1), jade, "Neon")
				part(hub, "Arrow", V(0.48, 0.12, 2.4), entrance * at(0.93 * edge, 0.46, 1) * turn(55 * edge), steel)
			end
		end
	end
	-- Flat navigational insignia. Keep the rear walkway open.
	for i, c in { steel, jade, limestone } do
		round(hub, "Inlay", 21 - i * 1.17, 0.12, at(0, 0.16 + 0.026 * i, 0), c, "SmoothPlastic")
	end
	for _, s in { -1, 1 } do
		oval(hub, "Laurel", V(4, 0.07, 9), at(3 * s, 0.33, 1.4) * turn(-s * 38), if s < 0 then jade else "168479")
	end
	oval(hub, "Seed", V(3.1, 0.07, 6.65), at(0, 0.34, -3), steel)
	local core = oval(nodes, "Heart", V(0.2, 0.2, 0.2), at(0, 0.42, 0), gold, "Neon")
	core.Transparency = 1
	local spawn = part(hub, "Landing", V(9, 0.2, 7), at(0, 0.2, 18), bone, nil, true, "SpawnLocation")
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	-- Recessed court and market terraces leave the main walkway open.
	for _, side in { -1, 1 } do
		local court = obj(hub, "Folder", if side < 0 then "Orchard terrace" else "Market terrace")
		local base = at(25 * side, 0, 2)
		for k = -2, 2 do
			part(
				court,
				"Bay",
				V(18.64, 0.11, 12.74),
				base * at(0, 0.222, k * 12.89),
				if side < 0 then "6483A0" else "F3CF91",
				"SmoothPlastic"
			)
		end
		for _, d in { -1, 1 } do
			part(
				court,
				"Inlay",
				V(0.29, 0.13, 64.4),
				base * at(9.17 * d, 0.25, 0),
				if side < 0 then "86FFED" else "FFF2CB",
				"SmoothPlastic"
			)
		end
		for k = -1, 1 do
			part(court, "Post", V(0.62, 14, 0.62), base * at(side * 10.1, 7, 30 * k), steel, "Metal")
			round(court, "Finial", 1.1, 0.65, base * at(side * 10.1, 14, 30 * k), gold, "Metal")
			if k < 1 then
				local prev
				for j = 0, 10 do
					local p = base * V(side * 10.1, 13.66 - 2.9 * math.sin(pi * j / 10), 30 * k + j * 3)
					if prev then
						beam(court, "Wire", prev, p, 0.135, steel, "Metal")
					end
					if j > 0 and j < 10 then
						local tint = if j % 3 == 0 then "FF9B64" elseif j % 3 == 1 then "FFF6B7" else mint
						oval(court, "Bulb", V(0.69, 0.94, 0.69), F.new(p - V(0, 0.43, 0)), tint, "Neon")
					end
					prev = p
				end
			end
		end
	end
	local locker = obj(game.ReplicatedStorage, "Folder", "Equipment")
	-- Both machines face the promenade, with a clear walk through the middle.
	for id = 1, C.plots do
		local side = if id <= 3 then -1 else 1
		local center = nodes["Plot" .. id].CFrame.Position.Z
		for _, spec in { { "Tempo", -11, "Boxing", "FF7652" }, { "Sprint", 11, "Speed", "59E2FF" } } do
			local key, offset, caption, c = table.unpack(spec)
			local f = at(side * 32, 0, center + offset) * turn(-90 * side)
			local boxing = key == "Tempo"
			local anchor =
				part(nodes, key .. id, V(0.4, 0.4, 0.4), f * at(0, 2.4, if boxing then 2.45 else 0.35), steel)
			anchor.Transparency = 1
			anchor.CastShadow = false
			anchor:SetAttribute("Plot", id)
			if id ~= 1 then
				continue
			end
			-- Only two templates exist. Clients attach them to their own markers.
			local kit = obj(locker, "Folder", key)
			prompt(kit, caption, "")
			kit.Interact.HoldDuration = 0
			kit.Interact.MaxActivationDistance = 6
			kit.Interact.KeyboardKeyCode = E.KeyCode.E
			f = anchor.CFrame:Inverse() * f
			round(kit, "Training pad", 9.6, 0.38, f * at(0, 0.35, 0), steel, "Metal")
			round(kit, "Training stripe", 9.28, 0.15, f * at(0, 0.58, 0), c, "Neon")
			round(kit, "Gym floor", 8.86, 0.09, f * at(0, 0.69, 0), "304558", "SmoothPlastic", true)
			if boxing then
				f *= at(0, 0, -1.15)
			end
			local function box(name, x, y, b, w, h, d, paint, mat)
				return part(kit, name, V(w, h, d), f * at(x, y, b), paint, mat or "Metal")
			end
			local function moving(o)
				o.Parent = kit
				o:SetAttribute("Equipment", key)
				return o
			end
			if boxing then
				for _, d in { -1, 1 } do
					box("Toe mark", 0.72 * d, 0.75, 3.55 + 0.33 * d, 0.63, 0.04, 1.12, c)
				end
				box("Bag support", 0, 5, -3.13, 0.77, 9.3, 0.77, blue)
				box("Hanger", 0, 9.3, -1.7, 0.79, 0.64, 4.7, bone)
				beam(kit, "Brace", f * V(0, 6.7, -3.13), f * V(0, 9, -1), 0.43, steel, "Metal")
				for _, d in { -1, 1 } do
					moving(beam(kit, "Strap", f * V(0, 9, 0), f * V(d * 1.1, 7, 0), 0.23, steel, "Metal"))
				end
				moving(round(kit, "Heavy bag", 3.42, 5.25, f * at(0, 4.63, 0), "BE3433", "Fabric"))
				for _, d in { -1, 1 } do
					moving(
						round(kit, "Leather cuff", 3.55, 0.61, f * at(0, 4.63 + 2.36 * d, 0), steel, "SmoothPlastic")
					)
					moving(
						round(kit, "Contrast stitch", 3.51, 0.15, f * at(0, 4.63 + 1.93 * d, 0), gold, "SmoothPlastic")
					)
				end
				moving(
					round(
						kit,
						"Target",
						1.82,
						0.2,
						f * at(0, 4.65, 1.68) * F.Angles(pi / 2, 0, 0),
						bone,
						"SmoothPlastic"
					)
				)
				moving(
					round(kit, "Bullseye", 1, 0.26, f * at(0, 4.65, 1.73) * F.Angles(pi / 2, 0, 0), c, "SmoothPlastic")
				)
			else
				local belt = box("Belt", 0, 1, 0, 5, 0.62, 8, blue)
				belt.CanCollide = true
				belt.CanQuery = true
				box("Tread", 0, 1.26, 0, 4.48, 0.21, 7.92, "152534", "SmoothPlastic")
				for _, d in { -1, 1 } do
					box("Deck rail", 2.5 * d, 1.31, 0, 0.44, 0.46, 8.48, c)
					beam(kit, "Support", f * V(2.48 * d, 1.39, -3.5), f * V(2.48 * d, 5, -2.36), 0.39, bone, "Metal")
					box("Grip", 2.48 * d, 4.85, -1.15, 0.48, 0.54, 3.5, steel)
				end
				for j = 0, 6 do
					moving(box("Belt cleat", 0, 1.4, j - 3, 3.97, 0.04, 0.14, "6598A7"))
				end
				box("Console", 0, 5, -2.57, 5.65, 1.94, 0.76, steel)
				box("Readout", 0, 5.07, -2.14, 4.77, 1.16, 0.14, "0B243C")
				for j = -4, 4 do
					local h = 0.22 + 0.65 * (math.sin(j * 0.73 + 0.66) ^ 2)
					box("Pace", j * 0.47, 4.59 + h / 2, -2.05, 0.31, h, 0.08, if j < 3 then c else gold, "Neon")
				end
			end
			local sign = box(
				"Station",
				0,
				if boxing then 9.5 else 6.33,
				if boxing then -0.18 else -2.56,
				5.63,
				1.02,
				0.36,
				steel
			)
			local board = obj(sign, "SurfaceGui", "Face")
			board.Face = E.NormalId.Back
			board.CanvasSize = r.Vector2.new(426, 75)
			board.LightInfluence = 0
			local line = obj(board, "TextLabel", "Activity")
			line.Text = string.upper(caption)
			line.Size = r.UDim2.fromScale(1, 1)
			line.BackgroundTransparency = 1
			line.FontFace = r.Font.fromName("GothamSSm", E.FontWeight.Bold)
			line.TextColor3 = r.Color3.fromHex(c)
			line.TextSize = 64
		end
	end
	-- A pair of fruiting canopies and a reflecting pool on the west walk.
	for _, z in { -19, 23 } do
		local bed = at(-21.7, 0, z)
		round(hub, "Planter", 9, 0.95, bed * at(0, 0.68, 0), steel, "Metal")
		round(hub, "Fern bed", 8.46, 0.46, bed * at(0, 1.18, 0), "4BA46B", "Grass")
		tree(hub, bed * at(0, 1.4, 0), 1.04, false)
		for k = 0, 6 do
			local stem = bed * turn(k * 360 / 7) * at(0, 1.62, 3.28)
			oval(hub, "Cushion", V(2.94, 1.52, 2.05), stem, "70C647", "Grass")
			oval(hub, "Bloom", V(0.8, 0.81, 0.8), stem * at(0.3, 0.81, 0), if k % 2 == 0 then "FFE06C" else "FF8F89")
		end
	end
	local pool = at(-21.7, 0, 2)
	for k, color in { steel, "F4D591", "109FBB", "63E9EE" } do
		round(hub, "Pool", 12 - k * 1.1, 0.4, pool * at(0, 0.29 + 0.2 * k, 0), color)
	end
	for j = 0, 7 do
		local f = pool * turn(j * 45) * at(0, 1.31, 1.04)
		oval(hub, "Lotus", V(1.46, 1, 3.82), f * F.Angles(-0.47, 0, 0), "FFF6CB")
		oval(hub, "Lotus", V(1, 1, 2.41), f * F.Angles(-1, 0, 0) * at(0, 0.46, 0.3), "FF96A0")
	end
	oval(hub, "Dew", V(2.6, 3.2, 2.6), pool * at(0, 3.52, 0), mint, "Neon")
	require("./Bazaar")(hub, nodes, obj, part, round, oval, beam, prompt)
	-- A low field guide beside the path replaces the third identical kiosk.
	local guideStand = at(12, 0, 44) * turn(-135)
	round(hub, "Desk base", 5.5, 0.57, guideStand * at(0, 0.37, 0), steel, "Metal")
	round(hub, "Stem", 1.3, 2.4, guideStand * at(0, 1.8, 0), gold, "Metal")
	local desk = guideStand * at(0, 3.55, 0) * F.Angles(0.49, 0, 0)
	local book = part(nodes, "Journal", V(5, 0.54, 3.6), desk, blue, "SmoothPlastic")
	for _, side in { -1, 1 } do
		local page = desk * at(side * 1.16, 0.4, 0) * F.Angles(0, 0, 0.1 * side)
		part(hub, "Page", V(2.22, 0.38, 3.37), page, "FFF2D4", "SmoothPlastic")
		for j = -1, 1 do
			part(hub, "Ink", V(1.46, 0.06, 0.12), page * at(0, 0.22, j * 0.56), steel)
		end
	end
	prompt(book, "Index", "")
	for i = 1, 3 do
		for _, s in { -1, 1 } do
			part(hub, "Evacuation stripe", V(1, 0.1, 4.4), at(s * 1.5, 0.23, -18 - i * 14) * turn(s * 46), jade, "Neon")
		end
	end
	local board = block(nodes, "Board", 29, 8, -62, 22, 12, 1, steel, "Metal")
	local screen = obj(board, "SurfaceGui", "Sign")
	screen.Face = E.NormalId.Back
	screen.CanvasSize = r.Vector2.new(880, 480)
	screen.SizingMode = E.SurfaceGuiSizingMode.FixedSize
	screen.LightInfluence = 0
	local function boardLabel(key, caption, top, h, size, color)
		local line = obj(screen, "TextLabel", key)
		line.Position = r.UDim2.fromOffset(40, top)
		line.Size = r.UDim2.fromOffset(800, h)
		line.BackgroundTransparency = 1
		line.Text = caption
		line.TextColor3 = r.Color3.fromHex(color)
		line.FontFace = r.Font.fromName("GothamSSm", E.FontWeight.Bold)
		line.TextSize = size
		line.TextScaled = true
		local cap = obj(line, "UITextSizeConstraint", "Cap")
		cap.MaxTextSize = size
	end
	boardLabel("Title", "SAVE AN EGG", 31, 69, 46, mint)
	boardLabel("Clock", "4:46", 104, 157, 152, "FFFCE5")
	boardLabel("Notice", "TRAIN    •    BREAK IN    •    RESCUE", 331, 53, 39, "FFD764")
	boardLabel("Discovery", "RETURN VIA THE CYAN EVAC PAD", 392, 46, 34, bone)
	for k = 1, 7 do
		local stripe = obj(screen, "Frame", "Lab" .. k)
		stripe.Size = r.UDim2.fromOffset(98, 24)
		stripe.Position = r.UDim2.fromOffset(55 + (k - 1) * 112, 282)
		stripe.BackgroundColor3 = r.Color3.fromHex(C.realms[k].color)
		stripe.BorderSizePixel = 0
		obj(stripe, "UICorner", "Fillet").CornerRadius = r.UDim.new(0, 8)
	end
	for _, s in { -1, 1 } do
		block(hub, "Display rim", 29, 8 + s * 6, -62, 23, 0.6, 1.4, mint, "Neon")
		block(hub, "Column", 29 + s * 10.9, 7, -62, 1.1, 14, 1.5, blue, "Metal")
	end
	-- Frontage. Two cooling drums, an illuminated crest and the ARK lettering.
	local plant = obj(world, "Folder", "Facility")
	local front = obj(plant, "Folder", "Portico")
	local face = C.gate(1)
	for _, s in { -1, 1 } do
		local x = s * 47
		for j = 0, 2 do
			local offset = s * (j - 1) * 11
			local height = 46 + 14 * (j % 2)
			local f = at(x + offset, 0, -face + 2 * j)
			structure(
				round(front, "Condenser", 11, height, f * at(0, height / 2, 0), if j == 1 then blue else steel, "Metal"),
				1,
				"Wall"
			)
			for k = 1, 3 do
				structure(
					round(
						front,
						"Gasket",
						11.6,
						0.87,
						f * at(0, height - 3 * k, 0),
						if k == 2 then gold else bone,
						"Metal"
					),
					1,
					"Wall"
				)
			end
			if j == 1 then
				burn(structure(round(front, "Stack fire", 9, 1, f * at(0, height, 0), "FF6636", "Neon"), 1, "Roof"), 15)
			end
		end
		for j = 0, 2 do
			local a, b = V(27 * s, 11 + j * 5, -face + 4), V(39 * s, 18 + j * 5, -face + 4)
			structure(beam(front, "Heat pipe", a, b, 2, if j == 1 then gold else blue, "Metal"), 1, "Wall")
		end
		tube(front, at(s * 41, 0, -81), mint, 13, s < 0, 1)
	end
	structure(block(front, "Marquee", 0, 38, -face + 4, 62, 15, 3, steel, "Metal"), 1, "Roof")
	for _, s in { -1, 1 } do
		structure(block(front, "Marquee trim", 0, 38 + s * 7.1, -face + 4.4, 64, 0.85, 4, gold, "Metal"), 1, "Roof")
	end
	local font = {
		S = { "01111", "10000", "10000", "01110", "00001", "00001", "11110" },
		A = { "01110", "10001", "10001", "11111", "10001", "10001", "10001" },
		V = { "10001", "10001", "10001", "10001", "10001", "01010", "00100" },
		E = { "11111", "10000", "10000", "11110", "10000", "10000", "11111" },
		N = { "10001", "11001", "11001", "10101", "10011", "10011", "10001" },
		G = { "01111", "10000", "10000", "10111", "10001", "10001", "01111" },
	}
	-- Merge adjacent lit pixels into strips. The marquee participates in the collapse.
	for i, ch in { "S", "A", "V", "E", "A", "N", "E", "G", "G" } do
		local x = (i - 5) * 6.12 + (if i < 5 then -2.35 elseif i > 6 then 2.35 else 0)
		for row, line in font[ch] do
			local first = 1
			while first <= 5 do
				local a, b = line:find("1+", first)
				if not a then
					break
				end
				local width = b - a + 1
				local c = if i >= 7 then gold elseif i <= 4 then "FFFEDE" else mint
				structure(
					block(
						front,
						"Letter",
						x + ((a + b) / 2 - 3),
						38 + (4 - row) * 1.36,
						-face + 5.9,
						width,
						1.37,
						1,
						c,
						"Neon"
					),
					1,
					"Sign"
				)
				first = b + 1
			end
		end
	end
	for _, s in { -1, 1 } do
		local f = at(s * 35, 39, -face + 5)
		local crest = structure(oval(front, "Rescue beacon", V(7, 9, 5), f, "FF7B3D", "Neon"), 1, "Wall")
		burn(crest, 9)
		structure(
			oval(front, "Rescue shell", V(5.3, 7.3, 3.8), f * at(0, 0, 1.5), "FFF1C7", "SmoothPlastic"),
			1,
			"Wall"
		)
		for _, dims in { V(1, 3.8, 0.46), V(3.35, 1, 0.46) } do
			structure(part(front, "Rescue cross", dims, f * at(0, 0, 3.48), "FF5233", "Neon"), 1, "Wall")
		end
	end
	for i, realm in C.realms do
		local g = obj(plant, "Folder", realm.name)
		local c, y, z = realm.color, C.gate(i), C.center(i)
		local m = at(0, 0, -z)
		require("./Matriarch")(nodes, i, m * at(0, 12.5, 4), c, obj, part, oval)
		local function shell(p, kind)
			return structure(p, i, kind or "Wall")
		end
		local function panel(n, x, h, b, w, v, d, color, mat, solid)
			return block(g, n, x, h, -z + b, w, v, d, color, mat, solid)
		end
		panel(
			"Foundation",
			0,
			-2,
			0,
			120,
			4,
			112,
			C.floorColor[i],
			if i == 4 then "Snow" elseif i == 1 or i == 3 then "Grass" else "Slate",
			true
		)
		local slab = block(nodes, "Door" .. i, 0, 12, -y, 24, 24, 3, steel, "Metal", true)
		label(slab, string.format("%02d   /   %s", i, realm.name), 12.9, c, 104)
		prompt(slab, "Hold to hit", "")
		slab.Interact.MaxActivationDistance = 17
		slab.Interact.HoldDuration = 0.16
		slab:SetAttribute("Health", C.durability[i])
		local function leaf(p, side)
			shell(p, "Gate")
			p:SetAttribute("Slide", side)
			return p
		end
		for _, s in { -1, 1 } do
			local mat = C.doorMaterials[i]
			leaf(block(g, "Steel leaf", s * 6, 12, -y + 1.6, 11.9, 24, 1.3, blue, mat), s)
			for k = 0, 3 do
				leaf(
					block(
						g,
						"Shield",
						s * 6.3,
						3 + k * 5.7,
						-y + 2.35,
						9.3,
						5.25,
						0.45,
						if k % 2 == 0 then steel else "2A4562",
						mat
					),
					s
				)
				local f = at(s * 5, 3 + k * 5.7, -y + 2.72)
				leaf(
					part(
						g,
						"Warning chevron",
						V(6, 1.33, 0.4),
						f * F.Angles(0, 0, s * 0.49),
						if k == 1 then gold else c,
						"Neon"
					),
					s
				)
			end
			leaf(block(g, "Keyline", s * 0.55, 12, -y + 2.3, 0.73, 23, 1, c, "Neon"), s)
			for j = 1, 3 do
				local crack = leaf(
					part(
						g,
						"Fracture",
						V(4, 0.3, 0.3),
						at(s * (j * 2.7), 15 - j * 1.6, -y + 3)
							* F.Angles(0, 0, s * (if j % 2 == 0 then 0.6 else -0.75)),
						"FFF5A0",
						"Neon"
					),
					s
				)
				crack.Transparency = 1
				crack:SetAttribute("Damage", j)
			end
			shell(panel("Bulkhead", s * 36, 19, 56, 48, 38, 4, steel, "Metal", true))
			shell(panel("Recess", s * 27, 16, 58, 18, 28, 2, blue, "Metal"))
			for j = 0, 3 do
				shell(panel("Cooling fins", s * 27, 7 + 5.6 * j, 59.15, 15, 2.4, 0.85, "132338", "Metal"))
				shell(panel("Fin", s * 27, 8 + 5.6 * j, 59.6, 15, 0.41, 0.8, c, "Neon"))
			end
			shell(panel("Vault", s * 14.5, 15, 56, 5.2, 30, 9, bone, "Metal"))
			shell(panel("Brace", s * 14.5, 13, 60.5, 3.8, 25, 2, blue, "Metal"))
			alarm(g, m * at(14 * s, 26, 62), i)
			shell(panel("Footing", s * 59, 6, 0, 3, 12, 112, steel, "Metal", true))
			shell(panel("Wall rail", s * 59, 33, 0, 3, 4, 112, blue, "Metal"))
			for k = -2, 2 do
				local b = k * 22.4
				glass(shell(panel("Observation pane", s * 59, 21, b, 1.3, 20, 22, c, "Glass", true), "Window"), 0.58)
				shell(panel("Rib", s * 58, 17, b - 11, 4, 34, 2, bone, "Metal"))
				shell(panel("Exit strip", s * 56.6, 6, b, 0.44, 0.55, 22, c, "Neon"))
				local a = m * V(s * 59, 34, b - 11)
				local v = m * V(s * 32, 48, b - 11)
				shell(beam(g, "Truss", a, v, 2.4, blue, "Metal"), "Roof")
				local f = m * at(s * 45.5, 41, b) * F.Angles(0, 0, -s * 0.478)
				glass(shell(part(g, "Canopy", V(30, 1, 22.2), f, "85CEEA", "Glass"), "Roof"), 0.68)
				shell(panel("Spine", s * 32, 48, b, 2, 3, 22.4, steel, "Metal"), "Roof")
				shell(panel("Grow lamp", s * 32, 46, b, 1, 0.6, 19, c, "Neon"), "Roof")
				if s == 1 then
					shell(panel("Tie", 0, 48, b - 11, 65, 2.5, 2, blue, "Metal"), "Roof")
					glass(shell(panel("Skylight", 0, 48, b, 63, 0.4, 22, "E0FAFF", "Glass"), "Roof"), 0.74)
				end
				local flank = at(s * 46, 0, -z + b)
				if i == 1 or i == 3 then
					tree(g, flank, 1 + ((k + 4) % 3) * 0.28, i == 3)
				elseif i == 2 then
					crystal(g, flank, 1.36 + (k % 2) * 0.54)
				elseif i == 4 then
					for j = 1, 4 do
						local a = flank * turn(j * 88) * at(0, 0, 4)
						local h = 9 + ((j * 7 + k) % 4) * 5
						part(
							g,
							"Ice sail",
							V(6, h, 8),
							a * at(0, h / 2, 0) * F.Angles(0, 0, 0.1),
							"9EE4F8",
							"Ice",
							false,
							"WedgePart"
						)
						oval(g, "Drift", V(12, 5, 12), a, bone, "Snow")
					end
				elseif i == 5 then
					local h = 7 + ((k + 3) % 3) * 6
					for j = -1, 1 do
						round(
							g,
							"Basalt pipe",
							7,
							h + 3 * j,
							flank * at(3 * j, (h + 3 * j) / 2, j * 5),
							"443545",
							"Basalt"
						)
						local coal = round(g, "Magma", 6, 1, flank * at(3 * j, h + 3 * j, j * 5), "FF7127", "Neon")
						if j == 1 then
							burn(coal, 7)
						end
					end
				elseif i == 6 then
					local f = flank * at(-s * 6, 10 + 4 * (k % 3), 0)
					round(g, "Levitating rock", 17, 5, f, "926457", "Rock")
					round(g, "Cloud garden", 18, 2, f * at(0, 3, 0), "7ECB78", "Grass")
					tree(g, f * at(0, 4, 0), 0.64, false)
					for j = 1, 6 do
						oval(g, "Nimbus", V(12, 8, 11), f * turn(j * 60) * at(0, -3, 6), "EDEAFF")
					end
				else
					for j = 1, 6 do
						local f = flank * turn(j * 63) * at(0, 3 + (j * 19 + k) % 25, 6) * F.Angles(j, 0.4, 0.7)
						part(
							g,
							"Gravity shard",
							V(j, 1.5 * j, j),
							f,
							if j % 2 == 0 then "6F46A1" else "332859",
							"Slate"
						)
						part(g, "Flux", V(j + 0.2, 0.4, j + 0.2), f, c, "Neon")
					end
				end
			end
			panel("Service line", s * 8, 0.07, 0, 0.34, 0.12, 112, c, "Neon")
			for j = -3, 3 do
				local b = j * 14
				part(g, "Tread", V(0.72, 0.1, 3), m * at(s * 1.1, 0.11, b) * turn(s * 46), c, "Neon")
			end
			tube(g, m * at(s * 31, 0, 41), c, 14, s == (if i % 2 == 0 then -1 else 1), i)
		end
		shell(panel("Lintel", 0, 31, 56, 31, 14, 7, blue, "Metal"), "Roof")
		shell(panel("Status bar", 0, 27, 60, 24, 0.9, 1.4, c, "Neon"), "Roof")
		for n = 1, 7 do
			shell(
				panel(
					"Tier",
					n * 2.7 - 10.8,
					30,
					60,
					2,
					2,
					1,
					if n <= i then gold else steel,
					if n <= i then "Neon" else "Metal"
				),
				"Roof"
			)
		end
		if i < 4 then
			landmark(g, m, i)
			for k, side in { -1, 1 } do
				local f = m * at(side * 32, 0, 6)
				round(g, "Seal", 6, 0.34, f, c, "Metal")
				local rune = part(
					nodes,
					"Seal" .. i .. "_" .. k,
					V(2.6, 2.6, 2.6),
					f * at(0, 3.8, 0) * F.Angles(0.7, 0, 0.7),
					if k == 1 then "8CEEFF" else "FFF188",
					"Neon"
				)
				label(rune, if k == 1 then "I   •   Moon" else "II   •   Sun", 3.7, "FFFBC9", 55)
				prompt(rune, "Attune", realm.name)
			end
		elseif i == 4 then
			for j = -3, 3 do
				local h = 34 - 5 * math.abs(j)
				panel("Borealis organ", j * 5, h / 2, -37, 4, h, 4, "76C5E5", "Ice")
				panel("Frozen note", j * 5, h * 0.6, -34.9, 0.8, h * 0.74, 0.5, "AFFEF8", "Neon")
			end
			waterfall(g, m * at(0, 0, -33), 26, 18)
		else
			local orb = if i == 5 then "FF8024" elseif i == 6 then "FFE8A9" else "160F2C"
			oval(g, "Core", V(17, 17, 17), m * at(0, 23, -25), orb, if i == 7 then "Slate" else "Neon")
			for j = 1, 30 do
				local f = m * at(0, 23, -25) * F.Angles(0, 0, j * pi / 15) * at(0, 13, 0)
				part(g, "Orbital", V(2.78, 1.3, 2), f, c, "Neon")
				if j % 3 == 0 then
					part(g, "Fin", V(1.7, 5, 2.2), f * at(0, 4, 0), gold, "Metal")
				end
			end
		end
		if i == 1 then
			grove(hub, g, nodes)
		end
		-- Give each threshold a distinct silhouette and clustered edge details.
		require("./Biome")(g, m, i, c, part, round, oval, beam)
		local exit = round(nodes, "Exit" .. i, 9, 0.5, m * at(17, 0.3, 1), mint, "Neon")
		label(exit, "EVAC", 5, mint, 55)
		prompt(exit, "Evacuate", "Emergency return")
		for _, s in { -1, 1 } do
			panel("Exit stanchion", 17 + s * 4, 3, 1, 1, 6, 1, blue, "Metal")
			panel("Exit beacon", 17 + s * 4, 6, 1, 1.36, 1.4, 1.36, mint, "Neon")
		end
		local hazard = round(nodes, "Leak" .. i, 8, 0.27, m * at(-15, 0.16, -14), "FF703B", "Neon")
		burn(hazard, 3)
		local spark = part(nodes, "Gust" .. i, V(2, 2, 2), m * at(-16, 3, 17) * F.Angles(0.7, 0, 0.7), gold, "Neon")
		label(spark, "Dash refill", 2.5, "FFEAA0", 24)
		for j, id in C.departments[i] do
			local xy = if i <= 3 then C.nests[j] else ({ { -20, 123 }, { 26, 156 }, { -26, 176 } })[j]
			local x, b = xy[1], 145 - xy[2]
			if j == 6 then
				x = 18
			end
			nest(g, nodes, m * at(x, 0, b), id, c)
		end
	end
	structure(block(plant, "End cap", 0, 17, -C.gate(8), 120, 34, 3, steel, "Metal", true), 7, "Wall")
	game.Workspace.FallenPartsDestroyHeight = -80
end
