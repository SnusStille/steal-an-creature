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
for _, home in { "Guide", "Burrow" } do
	local pad = nodes:WaitForChild(home)
	if not pad:FindFirstChild("Spirit") then
		decorate(pad, 22, 2.54, 64)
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
		draw(tag, 19 + p:GetAttribute("Realm"), 1, false)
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
local last = 0
return function(t, pos, reduced)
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
		local mid = CFrame.Angles(0, math.rad(realm.angle), 0) * Vector3.new(0, 0, -C.radius)
		tint = tint:Lerp(theme[i], math.clamp(1 - (pos - mid).Magnitude / 85, 0, 1))
	end
	skies.TintColor = tint
end
