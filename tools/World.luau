local r = require("@lune/roblox")
local C = require("../src/shared/Catalog")
local flower = require("./Flower")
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
local function island(g, m, radius, top, rock, trim)
	round(g, "Shelf", radius * 2, 3, m * at(0, -1.5, 0), top, "Grass", true)
	round(g, "Seam", radius * 2 - 0.5, 0.65, m * at(0, -3.15, 0), trim, "Neon")
	round(g, "Basalt", radius * 2 - 2, 11, m * at(0, -9, 0), rock, "Slate")
	round(g, "Keel", radius * 1.65, 10, m * at(0, -19, 0), rock, "Slate")
	for j = 1, 13 do
		local h = 11 + (j * 13 % 18)
		part(
			g,
			"Crag",
			V(14, h, 11),
			m * turn(j * 360 / 13) * at(0, -h / 2 - 4, -radius + 7) * F.Angles(0.29, 0.3, 0.1),
			rock,
			"Rock"
		)
	end
end
local function tree(g, m, s, jungle)
	local bark = jungle and "673D3C" or "593D37"
	local a, b, c =
		if jungle then "146664" else "176459",
		if jungle then "26A679" else "31AB6E",
		if jungle then "CFDC59" else "86D852"
	local function v(x, y, z)
		return m * (V(x, y, z) * s)
	end
	beam(g, "Trunk", v(0, -1, 0), v(-1, 11, 0), 3 * s, bark, "Wood")
	beam(g, "Bough", v(-1, 6, 0), v(4, 11, 1), 1.6 * s, bark, "Wood")
	for _, q in { { -3, 11, 0, 11, a }, { 4, 11, 1, 9, b }, { 0, 15, 0, 11, b }, { -2, 17, 1, 8, c } } do
		oval(g, "Crown", V(q[4], q[4] * 0.78, q[4]) * s, F.new(v(q[1], q[2], q[3])), q[5], "Grass")
	end
	if jungle then
		for k = -1, 1 do
			beam(g, "Liana", v(k * 3, 11, 2), v(k * 3, 3 + k, 2), 0.34 * s, "95BE44", "Grass")
		end
	end
end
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
local function bridge(g, m, i, c)
	part(g, "Crossing", V(19, 1, 46), m * at(0, -0.55, -76), "784E43", "WoodPlanks", true)
	for j = 0, 10 do
		part(g, "Plank", V(19, 0.14, 3.8), m * at(0, 0, -56 - j * 4), if j % 2 == 0 then "BC8555" else "C99261", "Wood")
	end
	for _, side in { -1, 1 } do
		part(g, "Inlay", V(0.32, 0.1, 44), m * at(8.7 * side, 0.1, -76), c, "Neon")
		part(g, "Rail", V(0.4, 2, 43), m * at(9.4 * side, 1, -76), "784E43", "Wood", true)
		for j = 0, 3 do
			lantern(g, m * at(side * 9.3, 0, -56 - j * 13), c)
		end
		local column = m * at(10.5 * side, 0, -52)
		part(g, "Gate", V(3, 14, 4), column * at(0, 7, 0), "284452", "Slate")
		for _, h in { 1, 12 } do
			part(g, "Band", V(3.6, 0.7, 4.6), column * at(0, h, 0), "EEB856", "Metal")
		end
		part(g, "Rune", V(0.5, 7, 0.2), column * at(0, 6, 2), c, "Neon")
	end
	local arch = part(g, "Lintel", V(26, 2, 4.5), m * at(0, 14, -52), "254853", "Slate")
	part(g, "Cornice", V(28, 0.55, 5), m * at(0, 15, -52), c, "Neon")
	label(arch, C.realms[i].name, 3, c, 106)
	for j = 1, 6 do
		local d = 12 + j * 5.8
		for _, s in { -1, 1 } do
			part(g, "Waymark", V(0.45, 0.09, 2.4), m * at(s * 0.78, 0.09, -d) * turn(s * 40), c, "Neon")
		end
	end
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
	prompt(egg, "Take egg • 100%", pet[1] .. " • " .. C.rarity[pet[2]])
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
		for k = -1, 1 do
			local pt = base * at(0, 0, 0)
			beam(g, "Elder root", pt * V(k * 10, 0, 7), pt * V(0, 18, 0), 4, "573644", "Wood")
			beam(g, "Elder limb", pt * V(0, 10, 0), pt * V(k * 13, 32, 1), 6, "694037", "Wood")
			for h = -1, 1 do
				local branch = pt * at(k * 14 + h * 3, 31 + h * 3, 4 + h * 6)
				oval(g, "Blossom", V(22, 12, 17), branch, ({ "F24D70", "FD7687", "FFAF93" })[h + 2], "Grass")
				local x = branch * at(2, -4, 5)
				beam(g, "Thread", x.Position, x * V(0, -8, 0), 0.15, "FEE498")
				oval(g, "Wish", V(1.3, 2, 1.3), x * at(0, -8, 0), "FFDE80", "Neon")
			end
		end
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
local function stepping(g, nodes, m, i, c)
	-- Bypass: a staggered series of small platforms. The middle ring refreshes dash.
	local side = if i == 2 then -1 else 1
	for j = 1, 5 do
		local f = m * at((21 + (j % 2) * 2) * side, 0, -50 - j * 9)
		round(g, "Step", 7.5, 3, f * at(0, -1.5, 0), "406C65", "Rock", true)
		round(g, "Glaze", 7.7, 0.14, f, c, "Neon")
		round(g, "Tread", 6.4, 0.15, f * at(0, 0.04, 0), "5F9A79", "Grass")
		if j == 3 then
			local spark =
				part(nodes, "Gust" .. i, V(2, 2, 2), f * at(0, 3.8, 0) * F.Angles(0.7, 0, 0.7), "FFF07E", "Neon")
			label(spark, "Dash refill", 3, "FFE596", 38)
		end
	end
	for _, z in { 51, 100 } do
		round(g, "Approach", 11, 3, m * at(side * 20, -1.41, -z), "519479", "Grass", true)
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
	local guide = dais(hub, "Guide", 8, 12)
	label(guide, "Mossy Bushfox", 5.45, "E1FFA6", 33)
	prompt(guide, "Track nest", "Mossy Bushfox  •  Uncommon")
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
	island(hub, F.identity, 56, "68B877", "335460", "FFE274")
	round(hub, "Plaza", 52, 0.12, at(0, 0, 0), "E2C493", "Sandstone")
	round(hub, "Inlay", 25, 0.2, at(0, 0.05, 0), "E09E42", "Metal")
	round(hub, "Pool", 23, 0.21, at(0, 0.06, 0), "46CFCC", "Glass")
	flower(part, hub)
	local core = oval(nodes, "Heart", V(5, 8, 5), at(0, 8, 0), "FFF593", "Neon")
	label(core, "Sanctuary", 6, "FFF1A4", 90)
	for _, angle in { 18, 42, -18, -42, 76, -76, 94, -94 } do
		local m = turn(angle) * at(0, 0, -43)
		round(hub, "Garden", 11, 0.15, m, "4D9D72", "Grass")
		for j = 1, 5 do
			local f = m * turn(j * 72) * at(0, 1, 3)
			oval(hub, "Hedge", V(4, 3, 4), f, "299566", "Grass")
			oval(hub, "Bloom", V(1.6, 1.6, 1.6), f * at(0, 1.4, 0), if j % 2 == 0 then "FF7896" else "FFCF5C")
		end
	end
	for j = 1, 16 do
		local m = turn(j * 22.5) * at(0, 0, -25)
		part(hub, "Mosaic", V(2.6, 0.09, 2.6), m * at(0, 0.09, 0) * turn(45), "FFF0A8")
	end
	local spawn = part(hub, "Landing", V(9, 0.2, 7), at(0, 0.15, 18), "FFF199", nil, true, "SpawnLocation")
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	for i = 1, C.plots do
		local m = turn(105 + (i - 1) * 30) * at(0, 0, -42)
		round(hub, "Porch", 20, 0.4, m * at(0, 0.19, 0), "906345", "WoodPlanks", true)
		local p = round(nodes, "Plot" .. i, 18, 0.2, m * at(0, 0.44, 0), "F0CA8D", "Sandstone")
		label(p, "Vacant", 7, "FFF7DE", 42)
		for _, side in { -1, 1 } do
			lantern(hub, m * at(7 * side, 0.4, -4), "FFDC71")
		end
		round(hub, "Perch", 5, 1.6, m * at(0, 1, -3), "477F6C", "Slate")
		tree(hub, m * at(-5, 0, -6), 0.63, false)
	end
	for i, name in { "Market", "DNA Lab", "Journal" } do
		local m = turn(({ 30, -30, 180 })[i]) * at(0, 0, -28)
		local c = ({ "FFD570", "FF9EAD", "AAE5FF" })[i]
		local kiosk = part(nodes, name, V(9, 3, 4), m * at(0, 1.5, 0), "603F3B", "Wood")
		label(kiosk, name, 7, c, 42)
		prompt(kiosk, "Open", name)
		for _, side in { -1, 1 } do
			part(hub, "Post", V(0.5, 6, 0.5), m * at(side * 4, 3, 0), "6D4742", "Wood")
		end
		for k = -2, 2 do
			part(
				hub,
				"Awning",
				V(2.2, 0.5, 6),
				m * at(k * 2.2, 6, 0) * F.Angles(0.18, 0, 0),
				if k % 2 == 0 then c else "FFF2C4"
			)
		end
	end
	for i, realm in C.realms do
		local g = obj(world, "Folder", realm.name)
		local m = turn(realm.angle)
		local center = m * at(0, 0, -C.radius)
		local color = realm.color
		local rock = ({ "324F4A", "3B375E", "5B4454" })[i]
		island(g, center, 53, ({ "60B369", "686BB3", "72A847" })[i], rock, color)
		bridge(g, m, i, color)
		landmark(g, center, i)
		if i == 1 then
			grove(hub, g, nodes)
		end
		stepping(g, nodes, m, i, color)
		for k, side in { -1, 1 } do
			local f = center * at(side * 32, 0, 6)
			round(g, "Seal", 6, 0.34, f, color, "Metal")
			local rune = part(
				nodes,
				"Seal" .. i .. "_" .. k,
				V(2.6, 2.6, 2.6),
				f * at(0, 3.8, 0) * F.Angles(0.7, 0, 0.7),
				if k == 1 then "8CEEFF" else "FFF188",
				"Neon"
			)
			label(rune, if k == 1 then "I   •   Moon" else "II   •   Sun", 3.7, "FFFBC9", 55)
			prompt(rune, "Attune", realm.name .. "  /  " .. (if k == 1 then "Moon" else "Sun"))
		end
		for j = 1, 18 do
			local ring = center * turn(j * 18 - 171) * at(0, 0, -48)
			if j == 2 or j == 17 then
				ring = center * turn(if j == 2 then -137 else 137) * at(0, 0, -48)
			end
			local s = 0.77 + (j * 7 % 5) * 0.24
			if math.abs(j * 18 - 171) < 85 then
				part(g, "Bluff", V(18, 19 * s, 15), ring * at(0, 6 * s, -4) * F.Angles(-0.18, 0, 0.08), rock, "Rock")
			end
			if i == 2 then
				crystal(g, ring, s)
			elseif i == 3 or j < 6 or j > 13 then
				tree(g, ring, s, i == 3)
			end
		end
		for k, xy in C.nests do
			local loc = m * at(xy[1], 0, -xy[2])
			nest(g, nodes, loc, (i - 1) * 6 + k, color)
			local a, b = (m * at(0, 0, -140)).Position, loc.Position
			for j = 1, 5 do
				local point = a:Lerp(b, j * 0.16)
				round(g, "Paver", 4.4, 0.08, F.new(point), if i == 2 then "9694C9" else "BEBC70", "Sandstone")
			end
			local detail = loc * at(if k % 2 == 0 then -7 else 7, 0, -4)
			if i == 2 then
				crystal(g, detail, 0.55)
			else
				tree(g, detail, 0.63, i == 3)
			end
			for j = 1, 4 do
				local f = detail * turn(90 * j) * at(0, 0, 3)
				round(g, "Stem", 0.38, 1.6, f * at(0, 0.8, 0), "FFEFBD")
				oval(
					g,
					"Cap",
					V(2.2, 1.22, 2.2),
					f * at(0, 1.65, 0),
					if j == 1 then color else "FD8067",
					if j == 1 then "Neon" else "SmoothPlastic"
				)
			end
		end
		if i == 2 then
			for j = -2, 2 do
				part(
					g,
					"Vault",
					V(22, 6, if j == 0 then 11 else 28),
					center * at(j * 19, 34 - j * j * 3, -34) * F.Angles(0, 0, -j * 0.27),
					rock,
					"Slate"
				)
				crystal(g, center * at(j * 18, 32 - j * j * 3, -24) * F.Angles(pi, 0, 0), 0.78)
			end
		elseif i == 3 then
			for j = 1, 6 do
				part(g, "Ziggurat", V(46 - 5 * j, 4, 19 - j), center * at(0, 2 + j * 4, -48), "AF8050", "Sandstone")
				part(g, "Frieze", V(47 - 5 * j, 0.5, 20 - j), center * at(0, 4 + j * 4, -48), color, "Metal")
			end
		end
	end
	game.Workspace.FallenPartsDestroyHeight = -80
end
