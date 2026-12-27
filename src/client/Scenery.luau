local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local C = require(RS.Bloom.Catalog)
local draw = require(script.Parent.Portrait)
local pasture = require(script.Parent:WaitForChild("Pasture"))
local player = Players.LocalPlayer
local nodes = workspace:WaitForChild("Bloomwake"):WaitForChild("Nodes")
local skies = Instance.new("ColorCorrectionEffect")
skies.Name = "Bloomwake"
skies.Saturation = 0.09
skies.Parent = Lighting
local theme = { Color3.fromRGB(246, 255, 242), Color3.fromRGB(213, 226, 255), Color3.fromRGB(255, 235, 202) }
local function billboard(part, size, height, range)
	local tag = Instance.new("BillboardGui")
	tag.Name = "Spirit"
	tag.Size = UDim2.fromScale(size, size * 13 / 15)
	tag.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	tag.MaxDistance = range
	tag.LightInfluence = 0
	tag.Parent = part
	return tag
end
local function decorate(part, style, y, range)
	local old = part:FindFirstChild("Spirit")
	if old then
		old:Destroy()
	end
	if style == 0 then
		return
	end
	local id = math.floor(style % 1000 / 10)
	local stage = style % 10
	local tag = billboard(part, 2.4 + stage * 0.65, y, range)
	draw(tag, id, stage, style >= 1000)
	return tag
end
for _, home in { "Guide", "Burrow", "FrogPool", "Heartwood" } do
	local pad = nodes:WaitForChild(home)
	if not pad:FindFirstChild("Spirit") then
		decorate(pad, if home == "FrogPool" then 12 elseif home == "Heartwood" then 32 else 22, 2.54, 64)
	end
end
-- Follow the server's moving heat front. Keep a solid silhouette for low graphics
-- settings and reduced motion, even when Roblox culls the fire particles.
local fronts = {}
local function heatFront(marker)
	if marker.Name ~= "Warden" then
		return
	end
	local flame = Instance.new("Fire")
	flame.Color = Color3.fromHex("FFAC3C")
	flame.SecondaryColor = Color3.fromHex("FF3821")
	flame.Size, flame.Heat = 8, 6
	flame.Parent = marker
	local glow = Instance.new("PointLight")
	glow.Range, glow.Brightness = 15, 2
	glow.Color = Color3.fromHex("FF6731")
	glow.Parent = marker
	local tips = {}
	for i = 1, 5 do
		local tip = Instance.new("Part")
		tip.Name = "Flare"
		tip.Anchored = true
		tip.CanCollide, tip.CanTouch, tip.CanQuery, tip.CastShadow = false, false, false, false
		tip.Material = Enum.Material.Neon
		tip.Color = Color3.fromHex(if i == 1 then "FFCB55" elseif i % 2 == 0 then "FF4324" else "FF852B")
		tip.Size = if i == 1 then Vector3.new(2.4, 4.1, 2.4) else Vector3.new(1.33, 3 + i * 0.37, 1.33)
		tip.Parent = marker
		tips[i] = tip
	end
	fronts[marker] = { near = true, tips = tips, glow = glow, flame = flame }
end
nodes.ChildAdded:Connect(heatFront)
for _, part in nodes:GetChildren() do
	heatFront(part)
end

-- Local cosmetics are weightless and don't affect the authoritative runner.
local function carryEgg(root, id, scale)
	local pack = Instance.new("Model")
	pack.Name = "Carry"
	local palette = C.species[id]
	local function add(name, shape, material, size, frame, paint)
		local part = Instance.new("Part")
		part.Name, part.Shape, part.Material = name, shape, material
		part.Massless = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Color = Color3.fromHex(paint)
		part.Size = size * scale
		part.CFrame = root.CFrame * CFrame.new(0, 0.27, 0.45 + 0.68 * scale) * (frame.Rotation + frame.Position * scale)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = root, part
		weld.Parent = part
		part.Parent = pack
	end
	local ball, metal = Enum.PartType.Ball, Enum.Material.Metal
	add("Shell", ball, Enum.Material.SmoothPlastic, Vector3.new(1.49, 2.05, 1.49), CFrame.identity, palette[4])
	for i = -1, 1 do
		local yaw = CFrame.Angles(0, i * 0.87, 0)
		add(
			"Spot",
			ball,
			Enum.Material.SmoothPlastic,
			Vector3.new(0.34, 0.41, 0.13),
			yaw
				* CFrame.new(0, if i == 0 then 0.51 else 0.28, if i == 0 then 0.62 else 0.69)
				* CFrame.Angles(-0.29, 0, 0),
			palette[5]
		)
	end
	for i = 1, 3 do
		add(
			"Cradle",
			Enum.PartType.Cylinder,
			if i == 2 then Enum.Material.Neon else metal,
			Vector3.new(if i == 2 then 0.09 else 0.25, 1.54, 1.54),
			CFrame.new(0, -0.17 * i, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			if i == 2 then "95F9FA" else "263C56"
		)
	end
	for _, size in { Vector3.new(0.18, 0.59, 0.09), Vector3.new(0.59, 0.18, 0.09) } do
		add("Medic", Enum.PartType.Block, Enum.Material.SmoothPlastic, size, CFrame.new(0, -0.34, 0.795), "FFF3D1")
	end
	pack.Parent = root
end

local stations = {}
local assigned
local function equip(plot)
	if assigned == plot then
		return
	end
	for _, station in stations do
		station.prompt:Destroy()
		station.kit:Destroy()
	end
	assigned = plot
	table.clear(stations)
	local locker = RS:WaitForChild("Equipment")
	for _, key in { "Sprint", "Tempo" } do
		local base = nodes:WaitForChild(key .. plot)
		local kit = locker:WaitForChild(key):Clone()
		local prompt = kit:WaitForChild("Interact")
		local pieces = {}
		for _, piece in kit:GetChildren() do
			if piece ~= prompt then
				piece.CFrame = base.CFrame * piece.CFrame
				if piece:GetAttribute("Equipment") == key then
					pieces[piece] = piece.CFrame
				end
			end
		end
		kit.Parent = base
		prompt.Triggered:Connect(function()
			RS.Action:FireServer("Workout", key)
		end)
		prompt.Parent = base
		stations[key] = { base = base, pieces = pieces, prompt = prompt, kit = kit }
	end
end
local function animateGym(t, reduced)
	for key, station in stations do
		local start = station.base:GetAttribute("Exercise")
		local age = if start then math.max(0, t - start) else 0
		local moving = start ~= nil and not reduced
		station.prompt.Enabled = not player:GetAttribute("Training") or player:GetAttribute("Training") == ""
		if not moving and not station.moving then
			continue
		end
		station.moving = moving
		local delta = CFrame.identity
		if moving then
			if key == "Tempo" then
				local pivot = station.base.CFrame * CFrame.new(0, 6.6, -3.6)
				local u = (age - 0.26) % 0.46
				local swing = if age < 0.26 then 0 else 0.22 * math.sin(math.pi * u / 0.46) * math.exp(-3.2 * u)
				delta = pivot * CFrame.Angles(swing, 0, 0) * pivot:Inverse()
			else
				delta = CFrame.new(-station.base.CFrame.LookVector * ((age * 6 + 0.5) % 1 - 0.5))
			end
		end
		for piece, rest in station.pieces do
			piece.CFrame = delta * rest
		end
	end
end

-- Only the server can complete a fusion. The intake is a local loop shared by
-- nearby players, with a two-second pulse when someone earns the hybrid.
local receiver = nodes:WaitForChild("DNA Lab")
local parts = {}
for _, piece in receiver:GetChildren() do
	local motion = piece:GetAttribute("Motion")
	if motion then
		table.insert(parts, { part = piece, motion = motion, rest = piece.CFrame, index = piece:GetAttribute("Phase") })
	end
end
local movingBelt = false
local function conveyor(t, pos, reduced)
	local active = not reduced and (receiver.Position - pos).Magnitude < 85
	if not active and not movingBelt then
		return
	end
	movingBelt = active
	local center = receiver.Position + Vector3.new(5, 3.17, 0)
	local age = t - (receiver:GetAttribute("FusionTime") or -100)
	local flare = if age >= 0 and age < 2 then math.sin(math.pi * age * 0.5) ^ 2 else 0
	local time = t % 3600
	local orbit = CFrame.new(center) * CFrame.Angles(0, time * 1.24 + flare * 2.7, 0) * CFrame.new(-center)
	local cradle = CFrame.new(center + Vector3.yAxis * (0.27 * math.sin(2 * time) + 0.45 * flare))
		* CFrame.Angles(0, -time * 0.63, 0)
		* CFrame.new(-center)
	for _, v in parts do
		local pose = v.rest
		if active then
			if v.motion == "Load" then
				local at = v.index * 3.72
				local progress = (at + time * 2.4) % 11.16
				local fade = math.clamp(math.min(progress, 11.16 - progress) / 0.95, 0, 1)
				pose = CFrame.new(0, -0.39 * (1 - fade), progress - at) * v.rest
				v.part.Transparency = 1 - fade
			elseif v.motion == "Belt" then
				pose = CFrame.new(0, 0, (time * 2.4 + 0.44) % 0.88 - 0.44) * v.rest
			elseif v.motion == "Core" then
				pose = cradle * v.rest
			else
				pose = orbit * v.rest
			end
		elseif v.motion == "Load" then
			v.part.Transparency = 0
		end
		v.part.CFrame = pose
	end
end
local function animateFire(t, pos, reduced)
	for marker, front in fronts do
		if not marker.Parent then
			fronts[marker] = nil
			continue
		end
		local near = (marker.Position - pos).Magnitude < 130
		front.flame.Enabled = near and not reduced
		front.glow.Enabled = near
		if not near and not front.near then
			continue
		end
		front.near = near
		local phase = if reduced then 0 else t * 3
		front.glow.Brightness = 2 + 0.35 * math.sin(phase * 3)
		for i, tip in front.tips do
			tip.Transparency = if near then 0.04 else 1
			local angle = i * math.pi * 0.5 + phase * 0.5
			local radius = if i == 1 then 0 else 1.65
			tip.CFrame = CFrame.new(marker.Position)
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(radius, -1 + 0.37 * math.sin(phase * 2 + i), 0)
				* CFrame.Angles(0.23, 0, if i == 1 then 0 else -0.34)
		end
	end
end
local followers = {}
local function connect(plr)
	local function attach()
		local ch = plr.Character
		local root = ch and ch:WaitForChild("HumanoidRootPart", 8)
		if not root or ch ~= plr.Character or not plr.Parent then
			return
		end
		local style = plr:GetAttribute("Familiar") or 0
		local tag = decorate(root, style, 1, 65)
		followers[plr] = tag
		local old = root:FindFirstChild("Carry")
		if old then
			old:Destroy()
		end
		local id = plr:GetAttribute("Egg") or 0
		if id > 0 then
			carryEgg(root, id, math.sqrt((plr:GetAttribute("CarrySize") or 100) / 100))
		end
	end
	plr.CharacterAdded:Connect(attach)
	plr:GetAttributeChangedSignal("Familiar"):Connect(attach)
	plr:GetAttributeChangedSignal("Egg"):Connect(attach)
	plr:GetAttributeChangedSignal("CarrySize"):Connect(attach)
	task.spawn(attach)
end
Players.PlayerAdded:Connect(connect)
Players.PlayerRemoving:Connect(function(plr)
	followers[plr] = nil
end)
for _, plr in Players:GetPlayers() do
	connect(plr)
end
local residents = {}
for i = 1, C.plots do
	local p = nodes:WaitForChild("Plot" .. i)
	local crests = {}
	local function medals()
		local mask = p:GetAttribute("Crests") or 0
		for j, realm in C.realms do
			if bit32.extract(mask, j - 1) == 1 and not crests[j] then
				local gem = Instance.new("Part")
				gem.Name = realm.name .. " crest"
				gem.Material = Enum.Material.Neon
				gem.Anchored = true
				gem.CanCollide, gem.CanQuery, gem.CanTouch = false, false, false
				gem.Size = Vector3.new(0.89, 0.89, 0.41)
				gem.Color = Color3.fromHex(realm.color)
				local aim = Vector3.new(0, p.Position.Y, p.Position.Z)
				gem.CFrame = CFrame.lookAt(p.Position, aim)
					* CFrame.new((j - 4) * 1.61, 2.92, 18.17)
					* CFrame.Angles(0, 0, math.pi * 0.25)
				gem.Parent = p
				crests[j] = gem
			elseif bit32.extract(mask, j - 1) == 0 and crests[j] then
				crests[j]:Destroy()
				crests[j] = nil
			end
		end
	end
	p:GetAttributeChangedSignal("Crests"):Connect(medals)
	medals()
	local side = math.sign(p.Position.X)
	p.Sign.StudsOffsetWorldSpace = Vector3.new(15.7 * side, 5.3, 0)
	for k = 1, 3 do
		local slot = if k == 1 then p else nodes:WaitForChild("Display" .. i .. "_" .. k)
		local function place()
			local style = slot:GetAttribute("Familiar") or 0
			local tag = decorate(slot, style, 1.8, 64)
			if tag then
				residents[slot] = { tag = tag, center = p.Position, plot = i, spot = k, style = style }
			else
				residents[slot] = nil
			end
		end
		slot:GetAttributeChangedSignal("Familiar"):Connect(place)
		place()
	end
	local function lantern()
		local lamp = p:FindFirstChild("Mint lantern")
		if p:GetAttribute("Lantern") and not lamp then
			local light = Instance.new("PointLight")
			light.Name = "Mint lantern"
			light.Color = Color3.fromHex("62FFE5")
			light.Brightness = 2.1
			light.Range = 15
			light.Parent = p
		elseif lamp and not p:GetAttribute("Lantern") then
			lamp:Destroy()
		end
	end
	p:GetAttributeChangedSignal("Lantern"):Connect(lantern)
	lantern()
	local function garden()
		local level = p:GetAttribute("Habitat") or 0
		for n = 1, 3 do
			local name = "Bud" .. n
			if n <= level and not p:FindFirstChild(name) then
				local bud = Instance.new("Part")
				bud.Name = name
				bud.Anchored = true
				bud.CanCollide = false
				bud.CanQuery = false
				bud.CanTouch = false
				bud.Material = Enum.Material.Neon
				bud.Color = Color3.fromHex(({ "75F5AF", "8FDEFF", "FF9FD5" })[n])
				bud.Size = Vector3.new(1.7, 1.7, 1.7)
				bud.CFrame = CFrame.new(p.Position + Vector3.new(side * 18.3, 3.8, (n - 2) * 9.3))
					* CFrame.Angles(0.7, 0, 0.7)
				bud.Parent = p
			elseif n > level and p:FindFirstChild(name) then
				p[name]:Destroy()
			end
		end
	end
	p:GetAttributeChangedSignal("Habitat"):Connect(garden)
	garden()
end
local motes = Instance.new("ParticleEmitter")
motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
motes.Color = ColorSequence.new(Color3.fromRGB(255, 229, 115), Color3.fromRGB(99, 255, 187))
motes.Lifetime = NumberRange.new(1.2, 2)
motes.Size = NumberSequence.new(0.35)
motes.Speed = NumberRange.new(4, 9)
motes.SpreadAngle = Vector2.new(65, 65)
motes.LightEmission = 1
motes.Parent = nodes:WaitForChild("Heart")
-- A local shower of gold pollen signals the shared event without replicating particles.
local shower = motes:Clone()
shower.Enabled = false
shower.Lifetime = NumberRange.new(2, 3)
shower.Acceleration = Vector3.new(4, -8, 2)
shower.SpreadAngle = Vector2.new(25, 25)
shower.Speed = NumberRange.new(1, 3)
shower.Rate = 17
local cloud = Instance.new("Part")
cloud.Anchored = true
cloud.CanCollide = false
cloud.CanTouch = false
cloud.CanQuery = false
cloud.Transparency = 1
cloud.Size = Vector3.new(48, 1, 48)
cloud.Parent = workspace
shower.Parent = cloud
-- Local motes stay close to the route and never affect collision or other players.
local sites = { nodes.Ember1, nodes.Ember2, nodes.Ember3, nodes.Burrow }
local glints = {}
for i, site in sites do
	local halo = Instance.new("PointLight")
	halo.Name = "Firefly"
	halo.Color = Color3.fromHex("FFE791")
	halo.Range = 11
	halo.Enabled = false
	halo.Parent = site
	local burst = motes:Clone()
	burst.Enabled = false
	burst.Speed = NumberRange.new(2, 6)
	burst.Lifetime = NumberRange.new(0.45, 0.9)
	burst.Parent = site
	glints[i] = { halo = halo, burst = burst }
end
local dots = {}
for i = 1, 9 do
	local dot = Instance.new("Part")
	dot.Name = "Wisp"
	dot.Shape = Enum.PartType.Ball
	dot.Anchored, dot.CanCollide, dot.CanQuery, dot.CanTouch = true, false, false, false
	dot.CastShadow = false
	dot.Material = Enum.Material.Neon
	dot.Transparency = 1
	dot.Size = Vector3.one * (if i % 3 == 0 then 0.37 else 0.22)
	dot.Color = Color3.fromHex(if i % 3 == 0 then "FFF099" else "9DFFD7")
	dot.Parent = workspace
	dots[i] = dot
end
local previous, completed = nil, nil
local function illuminate(t, pos, reduced, active, found, race)
	local done = if race then race.nextPoint - 1 else found
	if previous ~= active or completed ~= done then
		if not reduced and previous and (previous == done or (previous == 4 and done == 3)) then
			glints[previous].burst:Emit(25)
		end
		previous, completed = active, done
		for i, site in sites do
			glints[i].halo.Enabled = active == i
			if i <= 3 then
				site.Color = Color3.fromHex(if active == i then "FFF18F" elseif done >= i then "6CFAC8" else "88ACBA")
				site.Transparency = if done >= i then 0.62 else 0
				site.Sign.Enabled = i > done
			end
		end
	end
	if active then
		glints[active].halo.Brightness = if reduced then 1.6 else 1.8 + math.sin(t * 3.2) * 0.55
	end
	local delta = if active then (sites[active].Position - pos) * Vector3.new(1, 0, 1) else Vector3.zero
	local distance = delta.Magnitude
	if not active or distance < 5 or distance > 75 or pos.Z > -98 then
		if dots[1].Transparency < 1 then
			for _, dot in dots do
				dot.Transparency = 1
			end
		end
		return
	end
	local right = delta.Unit:Cross(Vector3.yAxis)
	local start = Vector3.new(pos.X, 0, pos.Z)
	for i, dot in dots do
		local u = i / 10
		local phase = if reduced then 0 else t * 5 - 8 * u
		dot.Position = start
			+ delta * u
			+ right * (0.85 * math.sin(u * 7) + 0.24 * math.sin(phase))
			+ Vector3.yAxis * (1.1 + 0.55 * math.sin(u * math.pi) + 0.23 * math.cos(phase))
		dot.Transparency = if reduced then 0.1 else 0.32 - 0.31 * math.sin(phase)
	end
end
-- Two mobile containment pods travel with the Eternal and Divine nests.
-- Nothing here controls loot. An absent encounter has no local pod.
local vaults = {}
for _, id in { 28, 29 } do
	local egg = nodes:WaitForChild("Egg" .. id)
	local pieces = {}
	local function add(size, paint, transparency, mat)
		local part = Instance.new("Part")
		part.Name = "Stasis"
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.Size = size
		part.Material = mat or Enum.Material.Neon
		part.Color = Color3.fromHex(paint)
		part.Transparency = 1
		part.CastShadow = false
		part.Parent = egg
		table.insert(pieces, { part = part, alpha = transparency or 0, restSize = size })
	end
	local c = C.species[id][5]
	add(Vector3.new(8.7, 7.6, 7.6), c, 0.72, Enum.Material.Glass)
	pieces[1].part.Shape = Enum.PartType.Cylinder
	for i = 1, 4 do
		add(Vector3.new(0.45, 8.5, 0.83), "233D64", 0, Enum.Material.Metal)
		add(Vector3.new(0.18, 5, 0.36), c)
		add(Vector3.new(1.05, 1.05, 1.05), if i % 2 == 0 then c else "FFF09F")
	end
	for _ = 1, 2 do
		add(Vector3.new(0.32, 8.2, 8.2), c, 0.18)
		pieces[#pieces].part.Shape = Enum.PartType.Cylinder
	end
	table.insert(vaults, { egg = egg, pieces = pieces })
end
local function stasis(t, pos, reduced)
	for _, v in vaults do
		local egg = v.egg
		local distance = (egg.Position - pos).Magnitude
		local active = egg:GetAttribute("Active") and egg.Transparency < 0.5 and distance < 96
		if not active then
			if v.visible then
				for _, item in v.pieces do
					item.part.Transparency = 1
				end
				v.visible = false
			end
			continue
		end
		local phase = if reduced then 0 else t * 0.67
		local u = if reduced then 0 else math.clamp((22 - distance) / 13, 0, 1)
		-- The base ring stays at the nest even around the largest shells.
		local scale = math.max(1, (egg:GetAttribute("SizePct") or 100) / 155)
		if scale ~= v.scale then
			for _, item in v.pieces do
				item.part.Size = item.restSize * scale
			end
			v.scale = scale
		end
		local center = CFrame.new(egg.Position + Vector3.yAxis * (3.45 * scale - egg.Size.Y * 0.5))
		local function place(i, frame, fade)
			local item = v.pieces[i]
			item.part.CFrame = if scale == 1
				then frame
				else frame.Rotation + (center.Position + (frame.Position - center.Position) * scale)
			item.part.Transparency = item.alpha + (1 - item.alpha) * (fade or 0)
		end
		local sideways = CFrame.Angles(0, 0, math.pi * 0.5)
		place(1, center * sideways, u)
		for j = 0, 3 do
			local m = center
				* CFrame.Angles(0, j * math.pi * 0.5 + phase, 0)
				* CFrame.new(0, 0, 3.8 + u * 1.3)
				* CFrame.Angles(u * 0.23, 0, 0)
			place(2 + j * 3, m)
			place(3 + j * 3, m * CFrame.new(0, 0.3, 0.49))
			place(4 + j * 3, m * CFrame.new(0, 5 + 0.26 * math.sin(phase * 3 + j), 0) * CFrame.Angles(0.7, phase, 0.7))
		end
		place(14, center * CFrame.new(0, -3.74, 0) * sideways)
		place(15, center * CFrame.new(0, 4.2 + 1.9 * u, 0) * sideways)
		v.visible = true
	end
end
local last = 0
local tags = game:GetService("CollectionService")
local wind = {}
for _, tag in { "WindTree", "SkySpark" } do
	local crown = tag == "WindTree"
	local function add(o)
		local cf = if crown then o:GetPivot() else o.CFrame
		wind[o] = { base = cf, crown = crown, phase = cf.X * 0.11 + cf.Z * 0.068 }
	end
	tags:GetInstanceAddedSignal(tag):Connect(add)
	tags:GetInstanceRemovedSignal(tag):Connect(function(o)
		wind[o] = nil
	end)
	for _, obj in tags:GetTagged(tag) do
		add(obj)
	end
end
-- Keep the three immutable neutral pivots, independent of every previous pose.
local mothers = {}
for i = 1, 7 do
	local model = nodes:WaitForChild("Mother" .. i)
	local perch = CFrame.new(0, 12.5, -C.center(i) + 4)
	local wings = {}
	for d, key in { [-1] = "Left", [1] = "Right" } do
		local group = model:WaitForChild(key)
		local hinge = perch * CFrame.new(1.7 * d, 0.5, -0.4)
		wings[d] = { group = group, hinge = hinge, rest = hinge:ToObjectSpace(group:GetPivot()) }
	end
	mothers[i] = { model = model, rest = model:GetPivot(), perch = perch, wings = wings }
end
local function flight(t, pos, reduced)
	for i, m in mothers do
		local door = nodes["Door" .. i]
		local dead = door:GetAttribute("MotherAlive") == false
		local near = (pos - m.perch.Position).Magnitude < 102
		if not near and dead == m.dead then
			continue
		end
		local age = if dead then math.clamp((t - (door:GetAttribute("MotherUntil") or t - 2)) / 1.35, 0, 1) else 0
		if dead and (reduced or not near) then
			age = 1
		end
		if dead and m.dead and m.gone then
			continue
		end
		local beat = if reduced then 0 else math.sin(t * 3.84 + i)
		local shift = CFrame.new(0, 0.49 * beat - 45 * age ^ 3, 0)
			* m.perch
			* CFrame.Angles(-0.34 * age, if reduced then 0 else 0.19 * math.sin(t * 0.85), 0)
			* m.perch:Inverse()
		m.model:PivotTo(shift * m.rest)
		for d, w in m.wings do
			w.group:PivotTo(shift * w.hinge * CFrame.Angles(0, 0, d * (0.24 * beat - 0.95 * age)) * w.rest)
		end
		m.dead, m.gone = dead, age == 1
	end
end
local lit = {}
local function ignite(id, egg, t)
	local flame = Instance.new("Fire")
	flame.Size = math.clamp(egg.Size.Y * 1.35, 5, 12)
	flame.Heat = 6
	flame.Color = Color3.fromHex("FFAC34")
	flame.SecondaryColor = Color3.fromHex("E63626")
	flame.Parent = egg
	local light = Instance.new("PointLight")
	light.Color = flame.Color
	light.Range = 17
	light.Parent = egg
	local source = egg:GetAttribute("Source") or 0
	local start = nodes[if source > 0 then "Egg" .. source else "Leak" .. C.realm(id)]
	local trail = {}
	for k = 1, 6 do
		local a = Instance.new("Attachment")
		local p = start.Position:Lerp(egg.Position, k / 7)
		a.Position = Vector3.new(p.X + math.sin(k * 2) * 0.82, 1, p.Z) - egg.Position
		a.Parent = egg
		local ember = Instance.new("Fire")
		ember.Size = 3.4
		ember.Heat = 4
		ember.Parent = a
		trail[k] = ember
	end
	return { flame = flame, light = light, trail = trail, start = t }
end
local function breeze(t, pos, reduced)
	for obj, v in wind do
		if not obj.Parent then
			continue
		end
		local amount = if reduced then 0 else math.clamp((102 - (pos - v.base.Position).Magnitude) / 32, 0, 1)
		if amount == 0 and not v.active then
			continue
		end
		v.active = amount > 0
		local a = math.sin(t * 1.52 + v.phase) * amount
		local b = math.sin(t * 0.97 + v.phase * 1.45) * amount
		if v.crown then
			obj:PivotTo((v.base + Vector3.new(0.23 * a, 0.077 * b, 0.15 * b)) * CFrame.Angles(0.044 * b, 0, 0.065 * a))
		else
			obj.CFrame = (v.base + Vector3.new(0, 1.2 * a, 0)) * CFrame.Angles(0.25 * b, a, 0)
		end
	end
	for id = 1, #C.species do
		if id == 19 then
			continue
		end
		local egg = nodes["Egg" .. id]
		local deadline = egg:GetAttribute("BurnAt")
		local v = lit[id]
		local visible = deadline
			and deadline > t
			and (pos - egg.Position).Magnitude < 140
			and nodes:GetAttribute("Phase") ~= "Collapse"
			and nodes:GetAttribute("Phase") ~= "Rebuilding"
		if not visible then
			if v then
				v.light:Destroy()
				v.flame:Destroy()
				for _, fire in v.trail do
					fire.Parent:Destroy()
				end
				lit[id] = nil
			end
			continue
		end
		if not v then
			v = ignite(id, egg, t)
			lit[id] = v
		end
		v.flame.Enabled = not reduced
		v.light.Brightness = if reduced then 2 else 3 + math.sin(9 * t)
		for n, fire in v.trail do
			fire.Enabled = not reduced and t - v.start >= n * 0.12 and t - v.start < n * 0.12 + 4
		end
	end
end
local function roam(t, pos, reduced)
	for slot, v in residents do
		local tag = v.tag
		if not tag.Parent or tag.Enabled == false or (v.center - pos).Magnitude >= 66 then
			continue
		end
		local root, _, _, hop = pasture(t, v.center, v.plot, v.spot, reduced)
		local scale = math.sqrt((slot:GetAttribute("SizePct") or 100) / 100)
		local size = (2.65 + (v.style % 10) * 0.46) * scale
		if size ~= v.size then
			tag.Size = UDim2.fromScale(size, size * 13 / 15)
			v.size = size
		end
		tag.StudsOffsetWorldSpace = root.Position - v.center + Vector3.yAxis * (size * 0.46 + hop)
	end
end
local function motion(t, pos, reduced)
	animateGym(t, reduced)
	flight(t, pos, reduced)
	roam(t, pos, reduced)
	conveyor(t, pos, reduced)
	animateFire(t, pos, reduced)
end
local function update(t, pos, reduced, activeLight, done, race)
	breeze(t, pos, reduced)
	illuminate(t, pos, reduced, activeLight, done, race)
	stasis(t, pos, reduced)
	for plr, tag in followers do
		if tag.Parent then
			local offset = if reduced then 0 else math.sin(t * 3) * 0.32
			tag.StudsOffset = Vector3.new(2.9, offset, 0)
		else
			followers[plr] = nil
		end
	end
	if t - last < 0.45 then
		return
	end
	last = t
	local active = C.event(t)
	cloud.Position = pos + Vector3.new(0, 17, 0)
	shower.Enabled = active and not reduced
	motes.Rate = if reduced then 0 elseif active then 16 else 3
	Lighting.ClockTime = if reduced then 14 else 14 + 6 * math.cos(t * math.pi / 150)
	local tint = Color3.new(1, 1, 1)
	for i, realm in C.realms do
		local mid = Vector3.new(0, 0, -C.center(i))
		tint =
			tint:Lerp(theme[i] or Color3.fromHex(realm.color), math.clamp(1 - (pos - mid).Magnitude / 85, 0, 1) * 0.33)
	end
	local hue = C.tints[nodes:GetAttribute("Weather") or 1]
	local sector = 1 + math.floor((-pos.Z - C.gate(1)) / 112)
	local hot = if sector >= 1 and sector <= 7 then nodes["Door" .. sector]:GetAttribute("Temperature") or 0 else 0
	local stress = math.clamp((hot - 40) / 66, 0, 1)
	skies.TintColor = tint:Lerp(Color3.fromHex(hue), 0.14):Lerp(Color3.fromHex("FFAD73"), 0.48 * stress)
	skies.Contrast = 0.1 * stress
end
return { motion = motion, update = update, equip = equip }
