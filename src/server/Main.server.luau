local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = require(RS.Bloom.Catalog)
local R = require(script.Parent.Rules)(C)
local X = require(script.Parent.Expedition)(C, R)
local profiles = require(script.Parent.Profiles)
local event = require(script.Parent.Titan)(C, R)
local action, update = RS.Action, RS.Update
local nodes = workspace.Bloomwake.Nodes
local origin = Vector3.new(0, 0, 18)
local online, plots, loading = {}, {}, {}
local closing = false
local pending = 0
local eggs, spots, ready = {}, {}, {}
local function clock()
	return workspace:GetServerTimeNow()
end
local function flat(p)
	return Vector3.new(p.X, 0, p.Z)
end
local facility = require(script.Parent.Facility)(C, clock(), math.random)
local trial = require(script.Parent.Firefly)(C, {
	flat(nodes.Ember1.Position),
	flat(nodes.Ember2.Position),
	flat(nodes.Ember3.Position),
	flat(nodes.Burrow.Position),
})
local exchange
local function tell(plr, s, msg, discovery)
	if plr.Parent ~= Players then
		return
	end
	update:FireClient(
		plr,
		s.p,
		s.run and s.run.id or 0,
		s.charge,
		s.plot,
		msg,
		discovery,
		s.seals,
		exchange.view(s),
		s.trial,
		s.combo or 0
	)
end
local function marker(parent, name, position)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = Vector3.one
	p.Transparency = 1
	p.Position = position
	p.Parent = parent
	return p
end
local function refresh(plr, s)
	local p = s.p
	local pet = p.pets[tostring(p.equip)]
	local style = if pet then p.equip * 10 + pet.stage + (if pet.aura then 1000 else 0) else 0
	plr:SetAttribute("SizePct", pet and pet.size or 100)
	plr:SetAttribute("Variant", pet and pet.variant or 1)
	plr:SetAttribute("Familiar", style)
	local plot = nodes["Plot" .. s.plot]
	local mask, crests = C.crests(p)
	plot:SetAttribute("Crests", mask)
	local rank = if crests == 7
		then "ARK Keeper"
		elseif crests > 0 then "Keeper " .. crests .. "/7"
		else C.count(p) .. "/" .. #C.species
	plot.Sign.Title.Text = plr.DisplayName .. "  •  " .. rank
	plot.Color = if p.Lantern > 0 then Color3.fromHex("8FFFE1") else Color3.fromHex("F0CA8D")
	plot.Material = if p.Lantern > 0 then Enum.Material.Neon else Enum.Material.Sandstone
	for k = 1, 3 do
		local id = p.slots[tostring(k)]
		local item = id and p.pets[tostring(id)]
		local part = if k == 1 then plot else nodes["Display" .. s.plot .. "_" .. k]
		local display = item or pet
		part:SetAttribute("SizePct", display and display.size or 100)
		part:SetAttribute("Variant", display and display.variant or 1)
		part:SetAttribute(
			"Familiar",
			if item
				then id * 10 + item.stage + (if item.aura then 1000 else 0)
				elseif k == 1 and not table.find({ p.slots["2"] or 0, p.slots["3"] or 0 }, p.equip) then style
				else 0
		)
		if k > 1 then
			part.Color = Color3.fromHex(if p.Habitat + 1 >= k then "6FE9CC" else "547082")
		end
	end
	nodes["Collect" .. s.plot].Sign.Title.Text = "Collect • " .. p.bank
	plot:SetAttribute("Habitat", p.Habitat)
end
local function clear(s)
	s.hold = nil
	if s.guard then
		s.guard:Destroy()
		s.guard = nil
	end
	s.entry = nil
	s.run = nil
	s.trial = nil
	s.player:SetAttribute("Egg", 0)
end
local function place(plr, s, root, t, msg)
	clear(s)
	X.reset(s, origin, t)
	root.CFrame = CFrame.new(origin + Vector3.new(0, 4, 0))
	root.AssemblyLinearVelocity = Vector3.zero
	tell(plr, s, msg)
end
local function character(plr)
	local ch = plr.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local h = ch and ch:FindFirstChildOfClass("Humanoid")
	if root and h and h.Health > 0 then
		return root, h
	end
	return nil
end
exchange = require(script.Parent.Exchange)(online, function(s)
	local root = character(s.player)
	return online[s.player] == s
		and not s.run
		and root
		and s.root == root
		and s.pos
		and s.pos.Magnitude <= C.hatchRadius
		and root.Position.Magnitude < 52
		and not s.profile.closed
		and s.profile.expires > os.time()
end, function(s, msg)
	tell(s.player, s, msg)
end)
local function usable(plr, t)
	local s = online[plr]
	if
		not s
		or closing
		or s.profile.closing
		or s.profile.closed
		or s.profile.expires <= os.time()
		or not X.limit(s, t)
	then
		return
	end
	local root = character(plr)
	if not root or s.root ~= root or t < s.blocked then
		return
	end
	return s, root
end
local function show(id, enabled)
	local egg = eggs[id]
	egg:SetAttribute("ReadyAt", ready[id])
	egg.Transparency = if enabled then 0 elseif egg:GetAttribute("Active") == false then 1 else 0.85
	egg.Interact.Enabled = enabled
	for _, spot in spots[id] do
		spot.Transparency = if enabled then 0 else 1
	end
end
local function extinguish(id, t)
	if not facility.cool(id, t) then
		return false
	end
	nodes:SetAttribute("HotNest", 0)
	eggs[id]:SetAttribute("BurnAt", nil)
	return true
end
local function take(plr, id)
	local t = clock()
	local s, root = usable(plr, t)
	if
		not s
		or s.trial
		or not facility.access(C.realm(id), t)
		or ready[id] ~= nil -- the next shell must have been rolled by Heartbeat
		or not facility.entries[id].active
		or (facility.entries[id].deadline and t >= facility.entries[id].deadline)
		or (root.Position - eggs[id].Position).Magnitude > 10
	then
		return
	end
	local ok, msg = X.take(s, id, flat(eggs[id].Position), t, ready)
	if ok then
		-- A fresh nest can appear before this runner gets home.
		local e = facility.entries[id]
		s.entry = { size = e.size, variant = e.variant, rescued = extinguish(id, t) }
		plr:SetAttribute("CarrySize", e.size)
		show(id, false)
		plr:SetAttribute("Egg", id)
		local g = marker(nodes, "Warden", s.run.guard + Vector3.yAxis * 4)
		g:SetAttribute("Realm", C.realm(id))
		g:SetAttribute("Target", plr.UserId)
		s.guard = g
	end
	if msg then
		tell(plr, s, msg)
	end
end
for i = 1, #C.species do
	if i == 19 then
		continue
	end
	local egg = nodes["Egg" .. i]
	eggs[i] = egg
	spots[i] = {}
	for j = 1, 3 do
		table.insert(spots[i], nodes["Spot" .. i .. "_" .. j])
	end
	egg.Interact.Triggered:Connect(function(plr)
		take(plr, i)
	end)
end
local function displayGate(i, t, damage)
	local door = nodes["Door" .. i]
	local hp = facility.gates[i]
	door.CanCollide = hp > 0
	door.Transparency = if hp > 0 then 0 else 1
	door.Interact.Enabled = hp > 0 and facility.open
	door.Interact.ObjectText = ""
	door.Sign.Title.Text =
		string.format("%02d • %s   %s", i, C.realms[i].name, if hp == 0 then "OPEN" else hp .. " HP")
	door:SetAttribute("Health", hp)
	if damage then
		door:SetAttribute("Damage", damage)
		door:SetAttribute("Impact", t)
	else
		door:SetAttribute("Impact", 0)
	end
	nodes:SetAttribute("Depth", facility.depth)
end
local locations = {}
for id, egg in eggs do
	locations[id] = egg.Position
end
local function spawnEgg(id, entry)
	local egg = eggs[id]
	local scale = entry.size / 100
	egg.Size = Vector3.new(3.6, 4.7, 3.6) * scale
	egg.Position = locations[entry.slot] + Vector3.yAxis * (2.35 * (scale - 1))
	egg.Color = Color3.fromHex(if entry.variant > 1 then C.tints[entry.variant] else C.species[id][4])
	egg:SetAttribute("Active", entry.active)
	egg:SetAttribute("Variant", entry.variant)
	egg:SetAttribute("SizePct", entry.size)
	egg:SetAttribute("BurnAt", nil)
	egg:SetAttribute("Burnt", false)
	for j, spot in spots[id] do
		local a = math.rad(j * 120)
		spot.Size = Vector3.new(1, 1.35, 1) * scale
		spot.Position = egg.Position + Vector3.new(-math.sin(a) * 1.55, 0.38, -math.cos(a) * 1.55) * scale
	end
	show(id, entry.active)
	if not entry.active then
		egg.Transparency = 1
	end
end
local function resetFloor()
	table.clear(ready)
	nodes:SetAttribute("Epoch", facility.epoch)
	nodes:SetAttribute("Weather", facility.weather)
	nodes:SetAttribute("Round", facility.index + 1)
	nodes:SetAttribute("HotNest", 0)
	for i = 1, 7 do
		displayGate(i)
	end
	for id, entry in facility.entries do
		spawnEgg(id, entry)
	end
	-- One replicated value captures the opening draw, even on a delayed connection.
	local mask = (if facility.entries[29].active then 1 else 0) + (if facility.entries[28].active then 2 else 0)
	nodes:SetAttribute("Sightings", (facility.index + 1) * 4 + mask)
end
resetFloor()
local function hit(s, root, i, t, chip)
	if not i or i > 7 or (flat(root.Position) - flat(nodes["Door" .. i].Position)).Magnitude > 15 then
		if chip then
			tell(s.player, s, "Stand beside the next closed door")
		end
		return
	end
	local n = facility.strike(s, i, t, chip)
	if n then
		displayGate(i, t, n)
		if not chip then
			s.player:SetAttribute("StrikeAt", t)
		end
		if chip or facility.gates[i] == 0 then
			tell(s.player, s, if facility.gates[i] == 0 then C.realms[i].name .. " open" else nil)
		end
		return true
	end
end
local function interact(key, fn)
	local point = nodes[key]
	point.Interact.Triggered:Connect(function(plr)
		local t = clock()
		local s, root = usable(plr, t)
		if
			not s
			or s.trial
			or (root.Position - point.Position).Magnitude > 10
			or (s.pos - flat(point.Position)).Magnitude > 10
		then
			return
		end
		fn(s, root, t)
	end)
end
local function transfer(s, root, point, t)
	X.reset(s, point, t)
	root.CFrame = CFrame.new(point + Vector3.yAxis * 4)
	root.AssemblyLinearVelocity = Vector3.zero
end
for key, stat in { Train = "strength", Tempo = "tempo", Sprint = "sprint" } do
	interact(key, function(s, root, t)
		local gain = facility.train(s, t, stat)
		if not gain then
			if s.p[stat] >= (if stat == "strength" then 999 else C.trainingLimit) then
				tell(s.player, s, "Max level")
			end
			return
		end
		nodes[key]:SetAttribute("Exercise", t)
		local line = if stat == "tempo"
			then string.format("Punch speed  %.1f/s", 1 / C.strikeDelay(s.p))
			elseif stat == "sprint" then string.format("Run speed  %.1f", C.speed(s.p))
			else "Power  " .. s.p.strength
		tell(s.player, s, line)
	end)
end
interact("Transit", function(s, root, t)
	if s.run then
		return
	end
	local n = facility.depth
	if n == 0 or not facility.access(n, t) then
		tell(s.player, s, "Break gate 01 first")
		return
	end
	transfer(s, root, Vector3.new(0, 0, -C.gate(n) - 10), t)
	tell(s.player, s, "Arrived • " .. C.realms[n].name)
end)
for i = 1, 7 do
	nodes["Door" .. i].Interact.Triggered:Connect(function(plr)
		local t = clock()
		local s, root = usable(plr, t)
		if s and hit(s, root, i, t, false) and facility.gates[i] > 0 then
			s.hold = { gate = i, expires = t + 8 }
		end
	end)
	nodes["Door" .. i].Interact.TriggerEnded:Connect(function(plr)
		local s = online[plr]
		if s and s.hold and s.hold.gate == i then
			s.hold = nil
		end
	end)
	interact("Exit" .. i, function(s, root, t)
		if not facility.access(i, t) then
			return
		end
		if s.run then
			if C.realm(s.run.id) ~= i or t - s.run.started < 0.75 then
				return
			end
			s.run.evacuated = true
		else
			place(s.player, s, root, t, "Evacuated")
		end
	end)
end
for i = 1, C.plots do
	interact("Collect" .. i, function(s)
		if s.plot ~= i or s.run then
			return
		end
		local bonus = s.p.bank
		if bonus <= 0 then
			tell(s.player, s, "Display a creature to earn a bonus")
			return
		end
		R.credit(s.p, bonus)
		s.p.bank = 0
		refresh(s.player, s)
		tell(s.player, s, "Collected +" .. bonus .. " nectar")
	end)
end
local function cycle(t)
	local reset, changed = facility.tick(t)
	if not changed then
		return
	end
	nodes:SetAttribute("Phase", facility.phase)
	if reset then
		resetFloor()
	end
	if not facility.open then
		nodes:SetAttribute("HotNest", 0)
		for i = 1, 7 do
			nodes["Door" .. i].Interact.Enabled = false
		end
		for id in eggs do
			show(id, false)
		end
	end
	for plr, s in online do
		local root = character(plr)
		if reset or not facility.open then
			s.seals = { 0, 0, 0 }
			s.combo = 0
			if root and (s.run or s.trial or root.Position.Z < -78) then
				place(plr, s, root, t, "Safety recall • collection protected")
			else
				clear(s)
				tell(plr, s)
			end
		end
	end
end
for i = 1, 3 do
	for k = 1, 2 do
		local seal = nodes["Seal" .. i .. "_" .. k]
		seal.Interact.Triggered:Connect(function(plr)
			local t = clock()
			local s, root = usable(plr, t)
			if not s or not facility.access(i, t) or s.trial or (root.Position - seal.Position).Magnitude > 10 then
				return
			end
			local _, msg = X.attune(s, i, k, flat(seal.Position), t)
			if msg then
				tell(plr, s, msg)
			end
		end)
	end
end
for i = 1, 3 do
	local ember = nodes["Ember" .. i]
	ember.Interact.Triggered:Connect(function(plr)
		local t = clock()
		local s, root = usable(plr, t)
		if
			not s
			or s.run
			or s.trial
			or not facility.access(1, t)
			or (root.Position - ember.Position).Magnitude > 10
			or (s.pos - flat(ember.Position)).Magnitude > 10
		then
			return
		end
		local ok, msg = R.collect(s.p, i)
		if ok then
			refresh(plr, s)
		end
		tell(plr, s, msg)
	end)
end
nodes.Burrow.Interact.Triggered:Connect(function(plr)
	local t = clock()
	local s, root = usable(plr, t)
	if not s or not facility.access(1, t) or (root.Position - nodes.Burrow.Position).Magnitude > 7 then
		return
	end
	local _, msg = trial.begin(s, t)
	if msg then
		tell(plr, s, msg)
	end
end)
action.OnServerEvent:Connect(function(plr, cmd, id)
	if type(cmd) ~= "string" or #cmd > 12 then
		return
	end
	local t = clock()
	local s, root = usable(plr, t)
	if not s then
		return
	end
	if cmd == "Sync" then
		tell(plr, s)
		return
	end
	if s.trial then
		if cmd == "EndLap" then
			s.trial = nil
			tell(plr, s, "Run cancelled • retry at the den")
			return
		end
		if cmd ~= "Dash" or t < s.trial.start then
			return
		end
	end
	if cmd == "Use" and id == 6 then
		hit(s, root, facility.depth + 1, t, true)
		return
	end
	if cmd == "List" or cmd == "Confirm" or cmd == "Cancel" then
		exchange.request(s, cmd, id, t)
		return
	end
	if cmd == "Dash" then
		if X.dash(s, t) then
			local hot = facility.burning
			if
				hot
				and (root.Position - eggs[hot].Position).Magnitude <= 12
				and (s.pos - flat(eggs[hot].Position)).Magnitude <= 12
				and extinguish(hot, t)
			then
				tell(plr, s, "Fire out  •  Nest saved!")
			end
			local helped = false
			for other, runner in online do
				if runner.run and X.assist(s, runner, t) then
					helped = true
					tell(other, runner, "Teammate slowed the fire!")
				end
			end
			tell(plr, s, if helped then "Fire slowed • keep running!" else nil)
		end
		return
	end
	if s.run and cmd ~= "Sound" and cmd ~= "Reduced" then
		tell(plr, s, "Finish the chase first")
		return
	end
	if cmd == "Sell" then
		local counter = nodes.Sell.Position
		if (root.Position - counter).Magnitude > 10 or (s.pos - flat(counter)).Magnitude > 10 then
			tell(plr, s, "Visit the red Sell stall")
			return
		end
	end
	if cmd == "Buy" or cmd == "Fuse" or cmd == "Evolve" then
		if s.pos.Magnitude > C.hatchRadius or root.Position.Magnitude > 52 then
			tell(plr, s, "Return to the sanctuary first")
			return
		end
	end
	local ok, msg = R.command(s.p, cmd, id)
	if ok and cmd == "Fuse" then
		nodes["DNA Lab"]:SetAttribute("FusionTime", t)
	end
	if ok then
		refresh(plr, s)
	end
	if ok or msg then
		tell(plr, s, msg, if ok and cmd == "Fuse" then 19 else nil)
	end
end)

local function leave(plr)
	local s = online[plr]
	if not s then
		return
	end
	exchange.cancel(s)
	online[plr] = nil
	clear(s)
	plots[s.plot] = nil
	local plot = nodes["Plot" .. s.plot]
	plot.Sign.Title.Text = "Vacant"
	plot:SetAttribute("Crests", 0)
	plot:SetAttribute("Familiar", 0)
	nodes["Collect" .. s.plot].Sign.Title.Text = "Income"
	for k = 2, 3 do
		nodes["Display" .. s.plot .. "_" .. k]:SetAttribute("Familiar", 0)
	end
	plot:SetAttribute("Habitat", 0)
	plot.Color = Color3.fromHex("F0CA8D")
	plot.Material = Enum.Material.Sandstone
	pending += 1
	if not profiles.save(s.profile, true) then
		warn("Final save unconfirmed", plr.UserId)
	end
	pending -= 1
end
local function join(plr)
	if loading[plr] or online[plr] or closing then
		return
	end
	local slot
	for i = 1, C.plots do
		if not plots[i] then
			slot = i
			break
		end
	end
	if not slot then
		plr:Kick("All six sanctuaries are occupied. Try another server.")
		return
	end
	plots[slot] = plr
	loading[plr] = true
	local profile = profiles.load(plr, R)
	loading[plr] = nil
	if not profile or closing or plr.Parent ~= Players then
		plots[slot] = nil
		if profile then
			pending += 1
			profiles.save(profile, true)
			pending -= 1
		elseif plr.Parent == Players then
			plr:Kick("Your journal is locked or unavailable. Please reconnect shortly.")
		end
		return
	end
	local t = clock()
	local s = X.join(R.prepare(profile.data), t)
	s.plot, s.profile, s.player = slot, profile, plr
	s.nextSave, s.pulse = t + 40 + slot, t + 10
	online[plr] = s
	refresh(plr, s)
	tell(plr, s)
end
Players.PlayerRemoving:Connect(leave)
Players.PlayerAdded:Connect(join)
for _, plr in Players:GetPlayers() do
	task.spawn(join, plr)
end

local function save(plr, s)
	local ok, reason = profiles.save(s.profile, false)
	if online[plr] ~= s then
		return
	end
	if not ok and reason == "locked" then
		plr:Kick("Journal session changed. Reconnect safely.")
	elseif not ok and reason == "offline" then
		s.nextSave = clock() + 10
		tell(plr, s, "Save delayed • retrying")
	end
end
local function tickPlayer(plr, s, t, dt)
	if s.profile.expires <= os.time() or s.profile.closed then
		plr:Kick("Save connection expired. Please reconnect.")
		return
	end
	if t >= s.nextSave and not s.profile.busy then
		s.nextSave = t + 45
		task.spawn(save, plr, s)
	end
	if t >= s.pulse then
		s.pulse = t + 10
		R.pulse(s.p)
		if s.p.equip == 3 then
			plr:SetAttribute("BloomTime", t)
		end
		nodes["Collect" .. s.plot].Sign.Title.Text = "Collect • " .. s.p.bank
		tell(plr, s)
	end
	local root, h = character(plr)
	if not root then
		if s.run or s.trial then
			local msg = if s.run then "Egg returned to its nest" else "Run cancelled"
			clear(s)
			tell(plr, s, msg)
		end
		s.root = nil
		return
	end
	if root ~= s.root then
		s.root = root
		place(plr, s, root, t)
		return
	end
	local pos = root.Position
	if
		(
			-pos.Z > C.gate(facility.depth + 1) + 1
			or (not facility.open and pos.Z < -80)
			or pos.Z > 97
			or math.abs(pos.X) > 97
			or (pos.Z < -89 and math.abs(pos.X) > 60)
		)
		or not (pos.Y >= -2 and pos.Y < 19)
		or not X.observe(s, flat(pos), t)
	then
		place(plr, s, root, t, "Back in the sanctuary")
		return
	end
	-- Repeat only while the same player is holding the same reachable door.
	local hold = s.hold
	if hold then
		local gate = nodes["Door" .. hold.gate]
		if
			t >= hold.expires
			or not gate.Interact.Enabled
			or s.run
			or s.trial
			or (root.Position - gate.Position).Magnitude > 17
			or s.profile.closing
			or t < s.blocked
		then
			s.hold = nil
		elseif t >= s.impact then
			-- Carry forward at most one tick of scheduling drift, never a backlog.
			local drift = math.clamp(t - s.impact, 0, 0.095)
			if hit(s, root, hold.gate, t, false) then
				s.impact -= drift
			else
				s.hold = nil
			end
		end
	end
	local sector = 1 + math.floor((-pos.Z - C.gate(1)) / 112)
	if sector >= 1 and sector <= 7 and pos.Y < 5 and (s.pos - flat(nodes["Leak" .. sector].Position)).Magnitude < 4 then
		if (s.slow or 0) <= t then
			tell(plr, s, "Hot spill • slowed")
		end
		s.slow = t + 0.9
	end
	h.WalkSpeed = X.speed(s, t) * (if (s.slow or 0) > t then 0.64 else 1)
	if s.trial then
		local state, note = trial.step(s, t)
		if state then
			tell(plr, s, note)
		end
		return
	end
	if not s.run then
		return
	end
	local gust = nodes["Gust" .. C.realm(s.run.id)]
	if X.refill(s, flat(gust.Position), t) then
		tell(plr, s, "Dash restored!")
	end
	local evacuated = s.run.evacuated
	local kind, msg, id = X.step(s, t, dt)
	if s.run then
		s.guard.Position = s.run.guard + Vector3.yAxis * 4
		if msg then
			tell(plr, s, msg)
		end
		return
	end
	if kind == "hatch" then
		local size = s.entry and s.entry.size
		local bonus = R.reward(s, id)
		if size then
			msg ..= "  •  " .. size .. "%"
		end
		if bonus > 0 then
			msg ..= (if s.combo > 1 then " • x" .. s.combo else " •") .. " +" .. bonus
		end
		if evacuated then
			transfer(s, root, origin, t)
		end
	end
	clear(s)
	if kind == "hatch" then
		s.sample = id
		refresh(plr, s)
		local paid = event:contribute(t, plr.UserId, online)
		for _, ally in paid do
			if ally == plr then
				msg = msg .. "  •  Titan +30"
			else
				tell(ally, online[ally], "Bloom Titan calmed • +30 nectar")
			end
		end
	end
	tell(plr, s, msg, id)
end
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.095 or closing then
		return
	end
	local t = clock()
	cycle(t)
	event:tick(t)
	for id, untilTime in ready do
		if facility.open and t >= untilTime then
			ready[id] = nil
			local entry = facility.respawn(id)
			if entry then
				spawnEgg(id, entry)
			end
		end
	end
	local cue, id = facility.heat(t, ready)
	if cue == "spark" then
		eggs[id]:SetAttribute("BurnAt", facility.entries[id].deadline)
		nodes:SetAttribute("HotNest", id)
	elseif cue == "burnt" then
		show(id, false)
		eggs[id].Transparency = 1
		eggs[id]:SetAttribute("Active", false)
		eggs[id]:SetAttribute("BurnAt", nil)
		eggs[id]:SetAttribute("Burnt", true)
		nodes:SetAttribute("HotNest", 0)
	end
	for plr, s in online do
		tickPlayer(plr, s, t, elapsed)
		exchange.tick(s, t)
	end
	if nodes:GetAttribute("Contributions") ~= event.total then
		nodes:SetAttribute("Contributions", event.total)
	end
	elapsed = 0
end)
game:BindToClose(function()
	closing = true
	for plr in online do
		task.spawn(leave, plr)
	end
	local deadline = os.clock() + 26
	while (pending > 0 or next(loading) or next(online)) and os.clock() < deadline do
		task.wait(0.1)
	end
end)
