-- All motion is a function of server time and immutable bind transforms. A
-- streamed-in pane joins the same wave, even on a late joining client.
local C = require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local sound = require(script.Parent.AudioMix)
local CS = game:GetService("CollectionService")
local nodes = workspace.Bloomwake.Nodes
local pieces, alarms, burners = {}, {}, {}
local dirty = true
local function watch(tag, cache, attach)
	local function register(p)
		if not cache[p] then
			cache[p] = attach(p)
			dirty = true
		end
	end
	CS:GetInstanceAddedSignal(tag):Connect(register)
	CS:GetInstanceRemovedSignal(tag):Connect(function(p)
		cache[p] = nil
	end)
	for _, p in CS:GetTagged(tag) do
		register(p)
	end
end
local function spark(p)
	local burst = Instance.new("ParticleEmitter")
	burst.Enabled = false
	burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	burst.Color = ColorSequence.new(Color3.fromHex("FFFCC0"), Color3.fromHex("FF8D37"))
	burst.LightEmission = 1
	burst.Lifetime = NumberRange.new(0.2, 0.8)
	burst.Speed = NumberRange.new(10, 26)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Acceleration = Vector3.new(0, -29, 0)
	burst.Parent = p
	return burst
end
watch("Breakaway", pieces, function(p)
	local loc = p.Position
	local h = (loc.X * 13.39 + loc.Y * 9.817 + loc.Z * 6.71) % 1
	local kind = p:GetAttribute("Motion")
	return {
		base = p.CFrame,
		opacity = p.Transparency,
		kind = kind,
		i = p:GetAttribute("Sector"),
		side = p:GetAttribute("Slide"),
		crack = p:GetAttribute("Damage"),
		seed = h,
		sign = if loc.X < 0 then -1 else 1,
	}
end)
watch("Beacon", alarms, function(p)
	return p:FindFirstChild("Pulse")
end)
watch("Furnace", burners, function(p)
	return true
end)
local hits, health, burst, smoke, popups = {}, {}, {}, {}, {}
-- One reusable damage label per lock. Impact is a server timestamp, so a
-- new client never replays a hit from an earlier part of the rescue.
local function damageLabel(gate)
	local sign = Instance.new("BillboardGui")
	sign.Name = "Hit"
	sign.Size = UDim2.fromOffset(148, 52)
	sign.MaxDistance = 46
	sign.AlwaysOnTop = true
	sign.Enabled = false
	local label = Instance.new("TextLabel")
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 34
	label.TextStrokeColor3 = Color3.fromHex("102447")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Parent = sign
	sign.Parent = gate
	return { sign = sign, label = label }
end
-- A travelling scanner reconstructs the seven sectors from back to front.
-- This arch is visual only, the server owns all blocking parts.
local scanner = {}
for k = 1, 3 do
	local beam = Instance.new("Part")
	beam.Name = "Assembly light"
	beam.Anchored = true
	beam.CanCollide, beam.CanTouch, beam.CanQuery = false, false, false
	beam.CastShadow = false
	beam.Material = Enum.Material.Neon
	beam.Size = if k == 2 then Vector3.new(124, 0.48, 1.3) else Vector3.new(0.42, 49, 1.3)
	beam.Transparency = 1
	beam.Color = Color3.fromHex("7BFFE0")
	beam.Parent = workspace
	scanner[k] = beam
end
for i = 1, 7 do
	local gate = nodes["Door" .. i]
	burst[i] = spark(gate)
	popups[i] = damageLabel(gate)
	local dust = Instance.new("ParticleEmitter")
	dust.Enabled = false
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Lifetime = NumberRange.new(1.7, 3)
	dust.Color = ColorSequence.new(Color3.fromHex("F4C890"), Color3.fromHex("556584"))
	dust.Size = NumberSequence.new(4, 23)
	dust.Transparency = NumberSequence.new(0.35, 1)
	dust.Speed = NumberRange.new(6, 23)
	dust.SpreadAngle = Vector2.new(96, 96)
	dust.Parent = gate
	smoke[i] = dust
end
local lastPhase, lastSec, stage, lastFire
local paused = false
local settling = false
local function ease(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
return function(t, pos, p, left, phase)
	local reduced = p.reduced
	local sec = math.ceil(left)
	if sec ~= lastSec then
		lastSec = sec
		if sec == 2 then
			sound.play("Buckling", nil, 0.54)
		end
		if
			left > 0
			and (
				sec == C.round.warn
				or sec == math.floor((C.round.warn + C.round.critical) / 2)
				or sec <= C.round.critical
			)
		then
			sound.play("Alarm", nil, if sec <= C.round.critical then 1.64 else 0.86)
		end
		if left > 0 and (not lastFire or t - lastFire > 4) then
			lastFire = t
			for base in burners do
				if (base.Position - pos).Magnitude < 21 then
					sound.play("Fire", base, 0.45)
					break
				end
			end
		end
	end
	if phase ~= lastPhase then
		if phase == "Collapse" then
			stage = 0
			sound.play("Collapse", nil, 0.52)
		elseif phase == "Rebuilding" then
			sound.play("Rebuild", nil, 0.78)
		end
		lastPhase = phase
		dirty = true
	end
	local falling = left <= 0
	local rising = phase == "Rebuilding"
	if rising and not reduced then
		local u = math.clamp((-left - C.round.fall) / C.round.rise, 0, 1)
		for k, beam in scanner do
			beam.CFrame = CFrame.new(61 * (k - 2), if k == 2 then 49 else 24.5, -C.gate(8) + 784 * u)
			beam.Transparency = 1 - 0.85 * math.min(1, 12 * u, 12 * (1 - u))
		end
	elseif scanner[1].Transparency ~= 1 then
		for _, beam in scanner do
			beam.Transparency = 1
		end
	end
	if falling and not rising then
		local wave = math.min(7, math.floor(-left / C.round.fall * 9) + 1)
		if wave ~= stage then
			-- Spatial debris can be several hundred studs away from recalled players.
			if stage < 3 and wave >= 3 then
				sound.play("GlassFall", nil, 1.43)
			end
			if stage < 7 and wave >= 7 then
				sound.play("GroundHit", nil, 0.48)
			end
			stage = wave
			if not reduced then
				smoke[wave]:Emit(38)
				burst[wave]:Emit(65)
			end
			sound.play(if wave % 2 == 1 then "Explosion" else "Debris", nodes["Door" .. wave], 0.58)
		end
	end
	for base in burners do
		local fire = base:FindFirstChild("Fuel")
		local soot = base:FindFirstChild("Soot")
		if fire then
			fire.Enabled = not reduced and not rising
		end
		if soot then
			soot.Enabled = not reduced and not rising
		end
	end
	for _, lamp in alarms do
		lamp.Brightness = if reduced
			then 1.4
			elseif left <= C.round.warn and not rising then 3 + 2 * math.cos(5 * t)
			else 1.35
	end
	local gates = {}
	local full = dirty or paused ~= reduced or left <= C.round.critical
	dirty = dirty or settling
	settling = false
	for i = 1, 7 do
		local gate = nodes["Door" .. i]
		local impact = gate:GetAttribute("Impact") or 0
		local hp = gate:GetAttribute("Health") or C.durability[i]
		local age = math.max(0, t - impact)
		gate.LocalTransparencyModifier = if falling then 1 else 0
		gate.Sign.Enabled = not falling
		local feedback = popups[i]
		local amount = gate:GetAttribute("Damage")
		feedback.sign.Enabled = not falling and impact > 0 and age < 0.64 and amount ~= nil
		if feedback.sign.Enabled then
			local u = if reduced then 0 else age / 0.64
			feedback.sign.StudsOffsetWorldSpace = Vector3.new(4, -4 + u * 5, 3.8)
			feedback.label.Text = if hp == 0 then "OPEN!" else "−" .. amount
			feedback.label.TextColor3 = Color3.fromHex(if hp == 0 then "93FF80" else "FFF277")
			feedback.label.TextTransparency = math.max(0, (u - 0.55) / 0.45)
			feedback.label.TextStrokeTransparency = feedback.label.TextTransparency
		end
		if health[i] ~= hp then
			health[i] = hp
			dirty = true
		end
		gates[i] = { hp = hp, age = age }
		if hits[i] ~= impact then
			dirty = true
			hits[i] = impact
			if impact > 0 and age < 0.6 then
				if not reduced then
					burst[i]:Emit(if hp == 0 then 55 else 14)
				end
				sound.play(
					if hp == 0 then "Break" elseif hp <= C.durability[i] * 0.45 then "Crack" else "Impact",
					gate,
					0.82
				)
				if hp == 0 and not reduced then
					smoke[i]:Emit(16)
				end
			end
		end
		if impact > 0 and age < 0.64 then
			dirty = true
			settling = true
		end
	end
	if not dirty and left > C.round.critical and paused == reduced then
		return
	end
	paused = reduced
	dirty = false
	for part, a in pieces do
		if not full and not a.side then
			continue
		end
		local cf, alpha = a.base, a.opacity
		local gate = gates[a.i]
		if a.side then
			if a.crack and gate.hp <= (1 - a.crack * 0.24) * C.durability[a.i] then
				alpha = 0
			end
			if gate.hp <= 0 then
				local u = if reduced then 1 else ease(gate.age / 0.63)
				cf *= CFrame.new(15 * a.side * u, -3 * u * u, 0) * CFrame.Angles(0, 0, -a.side * 0.2 * u)
				alpha = math.max(alpha, u)
			elseif not reduced and gate.age < 0.26 then
				cf += Vector3.new(0, 0, -math.sin(math.clamp(gate.age / 0.26, 0, 1) * math.pi) * 0.56)
			end
		end
		if falling then
			local step = (a.i - 1) * 0.095 + a.seed * 0.11
			local u = if rising
				then 1 - ease(((-left - C.round.fall) / C.round.rise - (0.58 - step)) / 0.37)
				else ease((-left / C.round.fall - step) / 0.29)
			if not reduced then
				local drop = math.max(0, cf.Position.Y - 1)
				local x = (if a.kind == "Window" then 15 elseif a.kind == "Roof" then -5 else 6)
				cf = (cf + Vector3.new(a.sign * x * u, -drop * u * u, math.sin(a.seed * 31) * 9 * u))
					* CFrame.Angles((a.seed - 0.5) * 1.8 * u, 0, a.sign * (0.32 + a.seed * 1.1) * u)
			else
				alpha = math.max(alpha, 0.8 * u)
			end
		elseif left <= C.round.critical and not reduced then
			cf += Vector3.new(0.23 * math.sin(13 * t + a.seed * 7), -0.4 * a.seed, 0) * math.clamp(
				1 - left / C.round.critical,
				0,
				1
			)
		end
		if part.CFrame ~= cf then
			part.CFrame = cf
		end
		if part.Transparency ~= alpha then
			part.Transparency = alpha
		end
	end
end
