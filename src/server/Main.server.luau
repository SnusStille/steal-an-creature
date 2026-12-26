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
		s.trial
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
	plr:SetAttribute("Familiar", style)
	local plot = nodes["Plot" .. s.plot]
	plot.Sign.Title.Text = plr.DisplayName .. "  •  " .. C.count(p) .. "/19"
	plot.Color = if p.Lantern > 0 then Color3.fromHex("8FFFE1") else Color3.fromHex("F0CA8D")
	plot.Material = if p.Lantern > 0 then Enum.Material.Neon else Enum.Material.Sandstone
	plot:SetAttribute("Familiar", style)
	plot:SetAttribute("Habitat", p.Habitat)
end
local function clear(s)
	if s.guard then
		s.guard:Destroy()
		s.guard = nil
	end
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
	egg.Transparency = if enabled then 0 else 0.85
	egg.Interact.Enabled = enabled
	for _, spot in spots[id] do
		spot.Transparency = if enabled then 0 else 1
	end
end
local function take(plr, id)
	local t = clock()
	local s, root = usable(plr, t)
	if not s or s.trial or (root.Position - eggs[id].Position).Magnitude > 10 then
		return
	end
	local ok, msg = X.take(s, id, flat(eggs[id].Position), t, ready)
	if ok then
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
for i = 1, 18 do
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
for i = 1, 3 do
	for k = 1, 2 do
		local seal = nodes["Seal" .. i .. "_" .. k]
		seal.Interact.Triggered:Connect(function(plr)
			local t = clock()
			local s, root = usable(plr, t)
			if not s or s.trial or (root.Position - seal.Position).Magnitude > 10 then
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
	if not s or (root.Position - nodes.Burrow.Position).Magnitude > 7 then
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
	if cmd == "List" or cmd == "Confirm" or cmd == "Cancel" then
		exchange.request(s, cmd, id, t)
		return
	end
	if cmd == "Dash" then
		if X.dash(s, t) then
			local helped = false
			for other, runner in online do
				if runner.run and X.assist(s, runner, t) then
					helped = true
					tell(other, runner, "Teammate distracted the guardian!")
				end
			end
			tell(plr, s, if helped then "Guardian distracted • keep running!" else nil)
		end
		return
	end
	if s.run and cmd ~= "Sound" and cmd ~= "Reduced" then
		tell(plr, s, "Finish the chase first")
		return
	end
	if cmd == "Buy" or cmd == "Fuse" or cmd == "Evolve" then
		if s.pos.Magnitude > C.hatchRadius or root.Position.Magnitude > 52 then
			tell(plr, s, "Return to the sanctuary first")
			return
		end
	end
	local ok, msg = R.command(s.p, cmd, id)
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
	plot:SetAttribute("Familiar", 0)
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
	local s = X.join(profile.data, t)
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
		R.credit(s.p, C.income(s.p))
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
	if not (pos.Y >= -2 and pos.Y < 19) or not X.observe(s, flat(pos), t) then
		place(plr, s, root, t, "Back in the sanctuary")
		return
	end
	h.WalkSpeed = X.speed(s, t)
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
	local kind, msg, id = X.step(s, t, dt)
	if s.run then
		s.guard.Position = s.run.guard + Vector3.yAxis * 4
		if msg then
			tell(plr, s, msg)
		end
		return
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
	event:tick(t)
	for id, untilTime in ready do
		if t >= untilTime then
			ready[id] = nil
			show(id, true)
		end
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
