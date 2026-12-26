local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local C = require(RS.Bloom.Catalog)
local draw = require(script.Parent.Portrait)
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
for _, home in { "Guide", "Burrow","FrogPool" } do
	local pad = nodes:WaitForChild(home)
	if not pad:FindFirstChild("Spirit") then
		decorate(pad, if home=="FrogPool" then 12 else 22, 2.54, 64)
	end
end
local function guardian(p)
	if p.Name ~= "Warden" then
		return
	end
	task.spawn(function()
		for _ = 1, 20 do
			if p:GetAttribute("Realm") and p:GetAttribute("Target") then
				break
			end
			task.wait(0.1)
		end
		if not p.Parent or not p:GetAttribute("Realm") then
			return
		end
		local tag = billboard(p, 9, 0, 120)
		tag.AlwaysOnTop = p:GetAttribute("Target") == player.UserId
		draw(tag, 30 + (p:GetAttribute("Realm")-1)%3, 1, false)
	end)
end
nodes.ChildAdded:Connect(guardian)
for _, p in nodes:GetChildren() do
	guardian(p)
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
			local carry = billboard(root, 2.2, 4.6, 80)
			carry.Name = "Carry"
			draw(carry, id, 1, false)
		end
	end
	plr.CharacterAdded:Connect(attach)
	plr:GetAttributeChangedSignal("Familiar"):Connect(attach)
	plr:GetAttributeChangedSignal("Egg"):Connect(attach)
	task.spawn(attach)
end
Players.PlayerAdded:Connect(connect)
Players.PlayerRemoving:Connect(function(plr)
	followers[plr] = nil
end)
for _, plr in Players:GetPlayers() do
	connect(plr)
end
for i = 1, C.plots do
	local p = nodes:WaitForChild("Plot" .. i)
	local function display()
		decorate(p, p:GetAttribute("Familiar") or 0, 3.8, 53)
		p.Sign.StudsOffsetWorldSpace = Vector3.new(0, 7.8, 0)
	end
	p:GetAttributeChangedSignal("Familiar"):Connect(display)
	for k=2,3 do
		local slot=nodes:WaitForChild("Display"..i.."_"..k)
		local function place() decorate(slot,slot:GetAttribute("Familiar") or 0,3.8,53) end
		slot:GetAttributeChangedSignal("Familiar"):Connect(place)
		place()
	end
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
				bud.CFrame = CFrame.new(p.Position)
					* CFrame.Angles(0, math.rad((i - 1) * 30 + 105 + (n - 2) * 28), 0)
					* CFrame.new(0, 3, -7)
					* CFrame.Angles(0.7, 0, 0.7)
				bud.Parent = p
			elseif n > level and p:FindFirstChild(name) then
				p[name]:Destroy()
			end
		end
	end
	p:GetAttributeChangedSignal("Habitat"):Connect(garden)
	garden()
	display()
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
local last = 0
return function(t, pos, reduced, activeLight, done, race)
	illuminate(t, pos, reduced, activeLight, done, race)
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
		local mid=Vector3.new(0,0,-C.center(i))
		tint=tint:Lerp(theme[i] or Color3.fromHex(realm.color),math.clamp(1-(pos-mid).Magnitude/85,0,1)*.33)
	end
	local hue=C.tints[nodes:GetAttribute("Weather") or 1]
	skies.TintColor=tint:Lerp(Color3.fromHex(hue),.14)
end
