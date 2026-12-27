-- Smoke the embedded LocalScript and its modules with mock signals, not pixels.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local d = r.deserializePlace(fs.readFile("SaveAnEgg.rbxl"))
local function signal()
	local s = {}
	function s:Connect(fn)
		table.insert(self, fn)
		return {
			Disconnect = function()
				local at = table.find(self, fn)
				if at then
					table.remove(self, at)
				end
			end,
		}
	end
	function s:fire(...)
		for _, f in ipairs(self) do
			f(...)
		end
	end
	return s
end
local class = {}
local function object(kind)
	return setmetatable({
		kind = kind,
		attrs = {},
		children = {},
		Activated = signal(),
		MouseEnter = signal(),
		MouseLeave = signal(),
		MouseButton1Up = signal(),
		MouseButton1Down = signal(),
		CanvasPosition = r.Vector2.zero,
		Triggered = signal(),
		PromptButtonHoldBegan = signal(),
		AbsoluteSize = r.Vector2.new(850, 420),
	}, {
		__index = class,
		__newindex = function(self, k, v)
			if k == "Parent" then
				table.insert(v.children, self)
			end
			rawset(self, k, v)
		end,
	})
end
function class:WaitForChild(k)
	return assert(self[k], k)
end
function class:FindFirstChild(k)
	return self[k]
end
function class:GetChildren()
	return self.children
end
function class:GetAttribute(k)
	return self.attrs[k]
end
function class:GetPropertyChangedSignal(key)
	self.signals = self.signals or {}
	self.signals[key] = self.signals[key] or signal()
	return self.signals[key]
end
function class:GetAttributeChangedSignal(key)
	return self:GetPropertyChangedSignal("attr_" .. key)
end
function class:ClearAllChildren()
	self.children = {}
end
function class:Clone()
	local clone = object(self.kind)
	for k, v in self do
		if k ~= "Parent" and k ~= "children" and type(v) ~= "table" then
			clone[k] = v
		end
	end
	for _, v in self.children do
		v:Clone().Parent = clone
	end
	return clone
end
function class:Destroy()
	if self.Parent then
		table.remove(self.Parent.children, table.find(self.Parent.children, self))
		self.Parent = nil
	end
end
function class:Play() end
function class:Stop() end
function class:Cancel() end
function class:Emit() end
function class:IsDescendantOf(ancestor)
	return self.Parent == ancestor
end
local function getButton(obj, name)
	if obj.kind == "TextButton" and obj.Text == name then
		return obj
	end
	for _, v in obj.children do
		local found = getButton(v, name)
		if found then
			return found
		end
	end
	return nil
end
local nodes = object("Model")
for _, o in d.Workspace.Bloomwake.Nodes:GetChildren() do
	local child = object("Part")
	nodes[o.Name] = child
	child.Name = o.Name
	if o:IsA("Model") then
		local function pivot(group)
			group.GetPivot = function(self)
				return self.cf or r.CFrame.identity
			end
			group.PivotTo = function(self, cf)
				self.cf = cf
			end
		end
		pivot(child)
		child.cf = r.CFrame.new(0, 12.5, -141)
		child.Left = object("Model")
		child.Right = object("Model")
		pivot(child.Left)
		pivot(child.Right)
		child.Parent = nodes
		continue
	end
	child.CFrame = o.CFrame
	child.Position = o.CFrame.Position
	child.Size = o.Size
	child.Interact = object("ProximityPrompt")
	child.Interact.HoldDuration = 0.16
	child.Sign = { Title = {}, Clock = {}, Notice = {}, Discovery = {} }
	if child.Name == "Board" then
		for k = 1, 7 do
			child.Sign["Lab" .. k] = {}
		end
	end
	for _, item in o:GetChildren() do
		if item:GetAttribute("Equipment") or item:GetAttribute("Motion") then
			local v = object("Part")
			v.CFrame = item.CFrame
			v.start = v.CFrame
			v.attrs.Equipment = item:GetAttribute("Equipment")
			v.attrs.Motion = item:GetAttribute("Motion")
			v.attrs.Phase = item:GetAttribute("Phase")
			v.Parent = child
		end
	end
	child.Parent = nodes
end
nodes.ChildAdded = signal()
nodes.attrs.Depth = 7
nodes.attrs.Epoch = 999
local player = object("Player")
player.PlayerGui = object("PlayerGui")
player.Character = object("Model")
player.Character.HumanoidRootPart = { Position = r.Vector3.new(0, 4, 18) }
local action = {}
function action:FireServer(cmd, id)
	self.sent = { cmd, id }
end
local update = signal()
local RS = object("ReplicatedStorage")
RS.Action = action
RS.Update = { OnClientEvent = update }
RS.Bloom = object("Folder")
RS.Equipment = object("Folder")
for _, model in d.ReplicatedStorage.Equipment:GetChildren() do
	local master = object("Folder")
	RS.Equipment[model.Name] = master
	function master:Clone()
		local kit = object("Folder")
		kit.Interact = object("ProximityPrompt")
		for _, piece in model:GetChildren() do
			if piece:IsA("BasePart") then
				local clone = object("Part")
				clone.Name = piece.Name
				clone.CFrame = piece.CFrame
				clone.attrs.Equipment = piece:GetAttribute("Equipment")
				clone.Parent = kit
			end
		end
		return kit
	end
end
RS.ForestCards = object("Folder")
local cards = d.ReplicatedStorage.ForestCards
RS.ForestCards.attrs.Chunks = cards:GetAttribute("Chunks")
for _, stream in cards:GetChildren() do
	RS.ForestCards[stream.Name] = stream
end
RS.Bloom.Audio = d.ReplicatedStorage.Bloom.Audio
RS.Bloom.Catalog = d.ReplicatedStorage.Bloom.Catalog
RS.Bloom.Glyphs = d.ReplicatedStorage.Bloom.Glyphs
local heart = signal()
local crown = object("Model")
crown.Parent = nodes
crown.cf = r.CFrame.new(7, 8, 2)
function crown:GetPivot()
	return self.cf
end
function crown:PivotTo(cf)
	self.cf = cf
end
local atlasReads = 0
local services = {
	AssetService = {
		CreateEditableImage = function(_, opts)
			return {
				Size = opts.Size,
				WritePixelsBuffer = function(_, start, size, pixels)
					assert(size == r.Vector2.new(336, 192) and start == r.Vector2.zero)
					assert(buffer.tostring(pixels) == fs.readFile("assets/portraits/forest.rgba"))
					atlasReads += 1
				end,
			}
		end,
	},
	ProximityPromptService = { Enabled = true },
	Players = {
		LocalPlayer = player,
		PlayerAdded = signal(),
		PlayerRemoving = signal(),
		GetPlayers = function()
			return {}
		end,
	},
	ReplicatedStorage = RS,
	RunService = { Heartbeat = heart, PreSimulation = signal(), PreAnimation = signal() },
	TweenService = {
		Create = function()
			return object("Tween")
		end,
	},
	UserInputService = { InputBegan = signal(), InputChanged = signal() },
	GuiService = {},
	Lighting = object("Lighting"),
	SoundService = object("SoundService"),
	CollectionService = {
		GetInstanceAddedSignal = signal,
		GetInstanceRemovedSignal = signal,
		GetTagged = function(_, tag)
			return if tag == "WindTree" then { crown } else {}
		end,
	},
}
local workspace = object("Workspace")
workspace.GetServerTimeNow = function()
	return 1001
end
workspace.Bloomwake = object("Folder")
workspace.Bloomwake.Nodes = nodes
workspace.CurrentCamera = { CFrame = r.CFrame.identity }
local env = {
	Content = {
		fromObject = function()
			return "forest"
		end,
	},
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	workspace = workspace,
	TweenInfo = {
		new = function()
			return {}
		end,
	},
	Instance = { new = object },
	task = { spawn = function() end, delay = function() end },
}
for _, k in
	{
		"Vector3",
		"Vector2",
		"CFrame",
		"Color3",
		"Enum",
		"NumberRange",
		"NumberSequence",
		"ColorSequence",
		"UDim",
		"UDim2",
	}
do
	env[k] = r[k]
end
local f = object("Folder")
for _, m in d.StarterPlayer.StarterPlayerScripts.Bloom:GetChildren() do
	f[m.Name] = m
end
local function run(m)
	local e = table.clone(env)
	e.script = { Parent = f }
	e.require = run
	return luau.load(m.Source, { debugName = m.Name, environment = e })()
end
local simulateOffline = services.AssetService
services.AssetService = nil
local fallback = run(f.Portrait)(object("Frame"), 4, 1, false, true)
assert(#fallback.children > 12)
for _, stripe in fallback.children do
	assert(stripe.BackgroundColor3 == r.Color3.fromHex("101935"))
end
services.AssetService = simulateOffline
local draw = run(f.Portrait)
for i = 1, 6 do
	for _, locked in { true, false } do
		local picture = draw(object("Frame"), i, 1, false, locked)
		local tile = picture.children[1]
		assert(tile.kind == "ImageLabel" and tile.ImageContent == "forest")
		assert(tile.ImageColor3.R == (if locked then 0 else 1))
		assert(tile.ImageRectOffset == r.Vector2.new((i - 1) % 3 * 112, math.floor((i - 1) / 3) * 96))
	end
end
assert(atlasReads == 1)
print("Emerald Forest: 6 embedded portraits, shared RGBA data, concealed silhouettes and offline fallback passed")
run(f.Main)
local C = run(RS.Bloom.Catalog)
local R = require("../src/server/Rules")(C)
local p = R.new()
local function send(id, discovery)
	update:fire(p, id or 0, 0, 1, if discovery then "Hatch" else nil, discovery, { 0, 0, 0 })
	heart:fire(0.1)
end
local function click(name)
	local canvas = player.PlayerGui.children[1].children[1]
	local panel, keys
	for _, obj in canvas.children do
		if obj.Name == "FieldKit" then
			panel = obj
		elseif obj.Name == "Shortcuts" then
			keys = obj
		end
	end
	if name == "Journal" then
		getButton(if panel.Visible then panel else keys, "Index").Activated:fire()
		return
	end
	local button = assert(getButton(player.PlayerGui, name), "Missing button " .. name)
	button.Activated:fire()
end
send()
if require("@lune/process").env.HUD_PREVIEW == "1" then
	local snap = require("../tools/Preview")
	local canvas = player.PlayerGui.children[1].children[1]
	local size = canvas.AbsoluteSize
	canvas.AbsoluteSize = r.Vector2.new(1260, 820)
	nodes.attrs.Depth = 0
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	local state = R.new()
	for _, i in { 1, 2, 3 } do
		R.hatch(state, i)
	end
	state.pets["1"].size = 147
	state.bag["2"] = 1
	state.bag["3"] = 8
	state.strength = 16
	state.nectar = 248
	state.bag["1"] = 3
	update:fire(state, 0, 0, 1, nil, nil, { 0, 0, 0 })
	heart:fire(0.1)
	snap(canvas, "HUD")
	player.attrs.Training = "Sprint"
	state.sprint = 14
	state.sprintXP = 327
	heart:fire(0.1)
	snap(canvas, "Training")
	player.attrs.Training = ""
	heart:fire(0.1)
	click("Journal")
	click("Map")
	snap(canvas, "Menu")
	click("Bag")
	snap(canvas, "Backpack")
	canvas.AbsoluteSize = r.Vector2.new(390, 768)
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	snap(canvas, "BagMobile")
	canvas.AbsoluteSize = r.Vector2.new(1260, 820)
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	click("Journal")
	snap(canvas, "Index")
	nodes.attrs.Depth = 7
	click("×")
	canvas.AbsoluteSize = size
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	send()
end
do
	local function find(o, k)
		if o.kind == k or o.Name == k then
			return o
		end
		for _, v in o.children do
			local found = find(v, k)
			if found then
				return found
			end
		end
	end
	local canvas = player.PlayerGui.children[1].children[1]
	local hud, compass, event, panel, keys =
		find(canvas, "Wallet"),
		find(canvas, "Compass"),
		find(canvas, "Countdown"),
		find(canvas, "FieldKit"),
		find(canvas, "Shortcuts")
	local function scale(o)
		return find(o, "UIScale").Scale
	end
	for _, dims in
		{
			{ 320, 568 },
			{ 360, 740 },
			{ 393, 810 },
			{ 545, 287 },
			{ 568, 320 },
			{ 768, 1024 },
			{ 1024, 768 },
			{
				1920,
				1080,
			},
			{
				850,
				420,
			},
		}
	do
		local w, h = dims[1], dims[2]
		canvas.AbsoluteSize = r.Vector2.new(w, h)
		canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
		assert(hud.Size.X.Offset * scale(hud) + event.Size.X.Offset * scale(event) < w - 24)
		assert(panel.Size.X.Offset * scale(panel) <= w - 12 and panel.Size.Y.Offset * scale(panel) <= h - 10)
		local top = h * 0.5 + panel.Position.Y.Offset - panel.Size.Y.Offset * scale(panel) * 0.5
		assert(top > (if h < 460 then 41 else 52) and h - top > panel.Size.Y.Offset * scale(panel) + 5)
		local centre = compass.Position.X.Scale * w + compass.Position.X.Offset
		local radius = compass.Size.X.Offset * scale(compass) * 0.5
		assert(centre + radius <= w - 5)
		assert(
			not getButton(canvas, "Menu")
				and not getButton(canvas, "Pets")
				and not find(canvas, "Inventory")
				and not find(canvas, "PetsShortcut")
				and not find(canvas, "BagShortcut")
		)
		local edge = w - 10
		for _, v in keys.children do
			if v.kind == "TextButton" and v.Visible ~= false then
				local right = keys.Position.X.Offset + (v.Position.X.Offset + v.Size.X.Offset) * scale(keys)
				local bottom = keys.Position.Y.Offset + (v.Position.Y.Offset + v.Size.Y.Offset) * scale(keys)
				assert(
					(
						right < centre - radius
						or bottom < compass.Position.Y.Offset
						or keys.Position.Y.Offset
							> compass.Position.Y.Offset + compass.Size.Y.Offset * scale(compass)
					)
						and bottom < h - 95
						and right + 92 < edge,
					"HUD bounds at " .. w .. "x" .. h
				)
			end
		end
	end
	local now = workspace.GetServerTimeNow
	click("Journal")
	workspace.GetServerTimeNow = function()
		return 1279
	end
	heart:fire(0.1)
	assert(nodes.Board.Sign.Clock.Text == "0:06" and nodes.Board.Sign.Notice.Text == "GET TO AN EVAC PAD!")
	assert(panel.Visible and not keys.Visible and find(panel, "MenuClock").Text == "0:06")
	workspace.GetServerTimeNow = now
	click("×")
	assert(services.ProximityPromptService.Enabled)
	local bag = find(hud, "Backpack")
	assert(bag.Position.X.Offset == 0 and bag.Position.Y.Offset == 0)
	p.Boots = 1
	bag.Activated:fire()
	assert(panel.Visible and getButton(panel, "Pals"))
	local saved = canvas.AbsoluteSize
	canvas.AbsoluteSize = r.Vector2.new(320, 568)
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	assert(panel.Size.Y.Offset == 620 and scale(panel) > 0.79)
	assert(panel.Size.X.Offset * scale(panel) < 320 and panel.Size.Y.Offset * scale(panel) <= 496.01)
	canvas.AbsoluteSize = saved
	canvas:GetPropertyChangedSignal("AbsoluteSize"):fire()
	click("Gear")
	click("Upgrade  •  350 nectar")
	assert(action.sent[1] == "Buy" and action.sent[2] == "Boots")
	p.Boots = 0
	services.UserInputService.InputBegan:fire({ KeyCode = r.Enum.KeyCode.B }, false)
	assert(not panel.Visible)
	local alert = find(canvas, "NestAlert")
	local function has(needle)
		for _, v in alert.children do
			if v.Text and v.Text:find(needle, 1, true) then
				return true
			end
		end
		return false
	end
	nodes.attrs.Sightings = 7
	heart:fire(0.1)
	assert(alert.Visible and has(C.sighting(29)) and has(C.sighting(28)))
	nodes.attrs.Sightings = 8
	heart:fire(0.1)
	assert(has("No Divine"))
	nodes.Egg1.attrs.BurnAt = 1023
	nodes.Egg1.attrs.Source = 0
	assert(crown.cf ~= r.CFrame.new(7, 8, 2))
	local pivot = player.Character.HumanoidRootPart
	local home = pivot.Position
	pivot.Position = r.Vector3.new(0, 4, -140)
	nodes.Door1.attrs.MotherUntil = 1016
	nodes.Door1.attrs.MotherAlive = true
	nodes.Door1.attrs.Temperature = 88
	heart:fire(0.1)
	assert(has("22s") and has("Emerald Forest"))
	p.reduced = true
	heart:fire(0.1)
	assert(crown.cf == r.CFrame.new(7, 8, 2))
	p.reduced = false
	nodes.Door1.attrs.MotherAlive = false
	nodes.Door1.attrs.MotherUntil = 999
	nodes.Door1.attrs.Temperature = 102
	heart:fire(0.1)
	assert(nodes.Mother1.cf.Position.Y < -30)
	pivot.Position = home
	nodes.Door1.attrs.MotherAlive = true
	heart:fire(0.1)
	assert(nodes.Mother1.cf.Position.Y > -1)
	nodes.Egg1.attrs.Burnt = true
	nodes.Egg1.attrs.BurnAt = nil
	heart:fire(0.1)
	assert(has("Nest lost"))
	nodes.Egg1.attrs.Burnt = nil
	nodes.attrs.Sightings = nil
	print("Inventory and world: backpack, keyboard, upgrades, dual sightings, fire warning and canopy motion passed")
	print("HUD: 9 simulated canvas sizes, menu countdown and shortcut bounds passed")
end
do
	click("Shop")
	assert(getButton(player.PlayerGui, "Buy  •  15 nectar"))
	click("Find Sell")
	heart:fire(0.1)
	assert(services.ProximityPromptService.Enabled)
	nodes.Market.Interact.Triggered:fire()
	click("Find Fuse")
	heart:fire(0.1)
	assert(services.ProximityPromptService.Enabled)
	nodes.Guide.Interact.Triggered:fire()
	click("Index")
	assert(getButton(player.PlayerGui, "Track this species"))
	click("×")
	local rig = nodes["DNA Lab"]
	local l = 0
	local priorTime = workspace.GetServerTimeNow
	workspace.GetServerTimeNow = function()
		return 1001.1
	end
	heart:fire(0.1)
	for _, v in rig.children do
		if v.attrs.Motion then
			assert(v.CFrame ~= v.start)
			l += 1
		end
	end
	assert(l == 53)
	workspace.GetServerTimeNow = priorTime
	p.reduced = true
	heart:fire(0.1)
	for _, v in rig.children do
		assert(v.CFrame == v.start)
	end
	p.reduced = false
	p.bag["3"] = 1
	nodes.Sell.Interact.Triggered:fire()
	click("Sell  •  +3 nectar")
	assert(action.sent[1] == "Sell" and action.sent[2] == 3)
	p.bag["3"] = nil
	heart:fire(0.1)
	assert(services.ProximityPromptService.Enabled)
	print("Market Walk: Shop, Index, Sell, auto-close and 53 moving fusion components passed")
end
do
	for n = 1, 6 do
		update:fire(p, 0, 0, n, nil, nil, { 0, 0, 0 })
		for i = 1, 6 do
			for _, kind in { "Sprint", "Tempo" } do
				local pad = nodes[kind .. i]
				assert(#pad.children == (if i == n then 2 else 0))
			end
		end
	end
	send()
	for _, kind in { "Sprint", "Tempo" } do
		local pad = nodes[kind .. "1"]
		local kit, prompt = pad.children[1], pad.children[2]
		prompt.Triggered:fire()
		assert(action.sent[1] == "Workout" and action.sent[2] == kind)
		local pieces = {}
		for _, v in kit.children do
			if v.attrs.Equipment == kind then
				pieces[v] = v.CFrame
			end
		end
		assert(next(pieces))
		pad.attrs.Exercise = 1000.67
		heart:fire(0.1)
		for v, ref in pieces do
			assert(v.CFrame ~= ref)
		end
		p.reduced = true
		heart:fire(0.1)
		for v, ref in pieces do
			assert(v.CFrame == ref)
		end
		pad.attrs.Exercise = nil
		p.reduced = false
	end
	print("All 6 clients see just two local machines and prompts on their own plot")
	local marker = object("Part")
	marker.Position = r.Vector3.new(0, 4, 0)
	marker.Name = "Warden"
	marker.Parent = nodes
	nodes.ChildAdded:fire(marker)
	heart:fire(0.1)
	assert(#marker.children == 7 and marker.children[1].Enabled and marker.children[3].Transparency < 0.1)
	marker.Position = r.Vector3.new(0, 4, -185)
	heart:fire(0.1)
	assert(not marker.children[1].Enabled and marker.children[3].Transparency == 1)
	marker.Parent = nil
	table.remove(nodes.children, table.find(nodes.children, marker))
	heart:fire(0.1)
	print("Gym and fire: two moving machines, rest transforms, reduced motion and hazard culling passed")
end
do
	local egg = nodes.Egg28
	local position = player.Character.HumanoidRootPart.Position
	local function visible()
		local n = 0
		for _, v in egg.children do
			if v.Name == "Stasis" and v.Transparency < 1 then
				n += 1
			end
		end
		return n
	end
	egg.attrs.Active = true
	egg.Transparency = 0
	player.Character.HumanoidRootPart.Position = egg.Position + r.Vector3.zAxis * 42
	heart:fire(0.1)
	assert(visible() == 15)
	player.Character.HumanoidRootPart.Position = egg.Position
	heart:fire(0.1)
	assert(visible() == 14)
	egg.attrs.Active = false
	heart:fire(0.1)
	assert(visible() == 0)
	player.Character.HumanoidRootPart.Position = position
	print("Rare encounter pod: active, approach, release and absence passed")
end
do
	local clock = workspace.GetServerTimeNow
	local shoulder = {
		C0 = r.CFrame.identity,
		Transform = r.CFrame.identity,
		Parent = player.Character,
		IsA = function(_, k)
			return k == "Motor6D"
		end,
	}
	function player.Character:GetDescendants()
		local result = {}
		for name, obj in self do
			if type(obj) == "table" and obj.IsA then
				obj.Name = name
				table.insert(result, obj)
			end
		end
		return result
	end
	player.Character.RightShoulder = shoulder
	nodes.Door1.Interact.PromptButtonHoldBegan:fire(player)
	workspace.GetServerTimeNow = function()
		return 1001.16
	end
	services.RunService.PreSimulation:fire()
	assert(shoulder.Transform ~= r.CFrame.identity)
	services.RunService.PreAnimation:fire()
	assert(shoulder.Transform == r.CFrame.identity)
	local left = table.clone(shoulder)
	player.Character.LeftShoulder = left
	local strike = player:GetAttributeChangedSignal("StrikeAt")
	strike:fire()
	workspace.GetServerTimeNow = function()
		return 1001.56
	end
	strike:fire()
	services.RunService.PreSimulation:fire()
	assert(left.Transform ~= r.CFrame.identity and shoulder.Transform == r.CFrame.identity)
	services.RunService.PreAnimation:fire()
	assert(left.Transform == r.CFrame.identity)
	p.reduced = true
	services.RunService.PreSimulation:fire()
	assert(shoulder.Transform == r.CFrame.identity)
	p.reduced = false
	local hip = table.clone(shoulder)
	local core = table.clone(shoulder)
	player.Character.RightHip = hip
	player.Character.Waist = core
	local at = 1002
	workspace.GetServerTimeNow = function()
		return at
	end
	for _, key in { "Tempo", "Sprint" } do
		player.attrs.Training = key
		player.attrs.WorkoutAt = at
		services.RunService.PreAnimation:fire()
		at += 0.11
		services.RunService.PreSimulation:fire()
		assert(
			hip.Transform ~= r.CFrame.identity
				and core.Transform ~= r.CFrame.identity
				and left.Transform ~= r.CFrame.identity
		)
		services.RunService.PreAnimation:fire()
		assert(hip.Transform == r.CFrame.identity and core.Transform == r.CFrame.identity)
		at += 1
	end
	local function constraint(part)
		local servo = table.clone(shoulder)
		servo.C0 = nil
		servo.IsA = function(_, name)
			return name == "AnimationConstraint"
		end
		servo.Attachment0 = { CFrame = r.CFrame.Angles(0.1, 0.45, -0.66) }
		servo.Attachment1 = { Parent = { Name = part } }
		return servo
	end
	local modern = constraint("RightUpperArm")
	player.Character.RightShoulder = nil
	player.Character.DynamicShoulder = modern
	player.Character.RightKnee = constraint("RightLowerLeg")
	for _, kind in { "Tempo", "Sprint" } do
		at += 2.1
		player.attrs.WorkoutAt = at
		player.attrs.Training = kind
		services.RunService.PreAnimation:fire()
		at += 23.51
		services.RunService.PreSimulation:fire()
		assert(modern.Transform ~= r.CFrame.identity, "Missing " .. kind .. " on R15")
		services.RunService.PreAnimation:fire()
		assert(modern.Transform == r.CFrame.identity)
	end
	services.UserInputService.InputBegan:fire({ KeyCode = r.Enum.KeyCode.W }, false)
	assert(action.sent[1] == "EndWorkout")
	player.attrs.Training = ""
	services.RunService.PreAnimation:fire()
	services.RunService.PreSimulation:fire()
	assert(modern.Transform == r.CFrame.identity)
	local visitor = object("Player")
	visitor.CharacterAdded = signal()
	local remote = constraint("LeftUpperArm")
	visitor.Character = {
		GetDescendants = function()
			return { remote }
		end,
	}
	remote.Name = "LeftShoulder"
	services.Players.PlayerAdded:fire(visitor)
	visitor.attrs.Training = "Tempo"
	visitor.attrs.WorkoutAt = at
	services.RunService.PreAnimation:fire()
	at += 0.26
	services.RunService.PreSimulation:fire()
	assert(remote.Transform ~= r.CFrame.identity)
	services.RunService.PreAnimation:fire()
	assert(remote.Transform == r.CFrame.identity)
	visitor.Character = nil
	services.RunService.PreSimulation:fire()
	assert(remote.Transform == r.CFrame.identity)
	services.RunService.PreAnimation:fire()
	print("Training: Motor6D, upgraded R15 constraints, server-only starts, observer motion and cleanup passed")
	workspace.GetServerTimeNow = clock
	print("Embedded strike: shoulder wind-up, release, restoration and reduced motion passed")
end
click("Journal")
assert(not getButton(player.PlayerGui, "3D view"))
click("Track this species")
send(1)
R.hatch(p, 1)
send(0, 1)
click("Journal")
click("Unequip")
assert(action.sent[1] == "Equip" and action.sent[2] == 1)
click("Evolve   •   45 nectar")
assert(action.sent[1] == "Evolve" and action.sent[2] == 1)
for _ = 1, 8 do
	click("›")
end
click("Map")
click("Boxing  •  0")
heart:fire(0.1)
click("Shop")
click("Buy  •  15 nectar")
assert(action.sent[1] == "Buy" and action.sent[2] == "Boots")
click("Map")
click("Fuse")
click("Fuse adult DNA   •   60 nectar")
assert(action.sent[1] == "Fuse")
click("Map")
assert(not getButton(player.PlayerGui, "Transit"))
click("Track biome")
send()
click("Journal")
click("Map")
click("Trade")
update:fire(p, 0, 0, 1, nil, nil, { 0, 0, 0 }, { sample = 1, token = 23, name = "Test", receive = 2 })
click("Confirm exchange")
assert(action.sent[1] == "Confirm" and action.sent[2] == 23)
click("Options")
click("Reduced motion    /    Off")
assert(action.sent[1] == "Reduced")
click("×")
for id = 2, 29 do
	R.hatch(p, id)
end
send(0, 19)
click("Journal")
click("Map")
click("Equip fox & follow")
assert(action.sent[1] == "Equip" and action.sent[2] == 2)
nodes.Guide.Interact.Triggered:fire()
send(0, 2)
click("Journal")
click("3D view")
click("Back to Index")
click("×")
R.command(p, "Equip", 2)
send()
for i = 1, 3 do
	assert(R.collect(p, i))
	send()
end
click("Journal")
click("Map")
click("Track Firefly Dash")
local function hasLabel(obj, prefix)
	if obj.kind == "TextLabel" and string.sub(obj.Text, 1, #prefix) == prefix then
		return true
	end
	for _, child in obj.children do
		if hasLabel(child, prefix) then
			return true
		end
	end
	return false
end
player.Character.HumanoidRootPart.Position = nodes.Egg2.Position
send()
assert(hasLabel(player.PlayerGui, "Firefly Dash  •  Start"))
send(2)
assert(hasLabel(player.PlayerGui, "RUN!") and hasLabel(player.PlayerGui, "Sanctuary   •"))
send()
assert(hasLabel(player.PlayerGui, "Firefly Dash  •  Start"))
click("Journal")
click("Map")
click("Track plot 1")
heart:fire(0.1)
assert(hasLabel(player.PlayerGui, "Follow the compass to your plot"))
nodes.Egg2.attrs.ReadyAt = 1007
nodes.Guide.Interact.Triggered:fire()
heart:fire(0.1)
assert(hasLabel(player.PlayerGui, "Nest 2  •  Ready in 6s"))
nodes.Egg2.attrs.ReadyAt = nil
heart:fire(0.1)
assert(not hasLabel(player.PlayerGui, "Nest 2  •  Ready in"))
print("Navigation HUD: egg chase overrides den, plot selection and synchronized nest timer passed")
local function lapFrame(nextPoint, start)
	update:fire(p, 0, 0, 1, nil, nil, { 0, 0, 0 }, {}, { nextPoint = nextPoint, start = start })
	heart:fire(0.1)
end
player.Character.HumanoidRootPart.Position = nodes.Burrow.Position
lapFrame(1, 1003)
assert(getButton(player.PlayerGui, "End run").Visible and not nodes.Burrow.Interact.Enabled)
assert(getButton(player.PlayerGui, "Get ready"))
click("End run")
assert(action.sent[1] == "EndLap")
send()
assert(nodes.Burrow.Interact.Enabled)
for i = 1, 4 do
	lapFrame(i, 995)
	assert(not nodes.Ember1.Interact.Enabled and not nodes.Burrow.Interact.Enabled)
	if i < 4 then
		player.Character.HumanoidRootPart.Position = nodes["Ember" .. i].Position
	end
end
p.firefly = 68
send()
assert(nodes.Burrow.Interact.Enabled and not getButton(player.PlayerGui, "End run").Visible)
click("Journal")
click("Map")
click("Bag")
click("Manage")
click("Favorite")
assert(action.sent[1] == "Favorite")
click("Lock")
assert(action.sent[1] == "Lock")
click("Remove")
assert(action.sent[1] == "Place")
click("Name")
click("All")
p.bag["1"] = 3
click("Bag")
assert(not services.ProximityPromptService.Enabled)
click("Eggs")
click("Use item")
assert(action.sent[1] == "Use" and action.sent[2] == 1)
click("Options")
click("Music   50%")
assert(action.sent[1] == "Music")
click("Map")
click("Track Firefly Dash")
print("Embedded Firefly HUD: map, start, cancel, lights, return gate, finish and retry passed")
print(
	"Built client script: startup, chase HUD, discovery, eight journal pages, pet collection, bag, market, fusion, map, settings and full collection passed"
)
do
	local anchor = nodes.Plot1
	local here = player.Character.HumanoidRootPart
	local pos = here.Position
	local getTime = workspace.GetServerTimeNow
	here.Position = anchor.Position + r.Vector3.yAxis * 3
	anchor.attrs.Familiar = 41
	anchor:GetAttributeChangedSignal("Familiar"):fire()
	local tag = anchor.children[#anchor.children]
	assert(tag.Name == "Spirit")
	heart:fire(0.1)
	local first = tag.StudsOffsetWorldSpace
	workspace.GetServerTimeNow = function()
		return 1002.25
	end
	heart:fire(0.1)
	assert((first - tag.StudsOffsetWorldSpace).Magnitude > 1)
	here.Position = pos
	workspace.GetServerTimeNow = getTime
	anchor.attrs.Familiar = 0
	anchor:GetAttributeChangedSignal("Familiar"):fire()
	print("Garden: fallback portrait follows the live resident path")
end
-- Exercise the actor lifecycle separately with substitute MeshParts and a flat
-- raycast. mesh.luau covers the real decoder and per-bone transforms.
local shown = {}
local count = 0
local now = 1000
local pulse = signal()
local function present(velocity, seconds)
	now += seconds or 0.1
	player.Character.HumanoidRootPart.AssemblyLinearVelocity = r.Vector3.new(velocity, 0, 0)
	pulse:fire(0.1)
end
services.RunService.Heartbeat = pulse
services.Players.GetPlayers = function()
	return { player }
end
workspace.GetServerTimeNow = function()
	return now
end
workspace.Raycast = function()
	return { Position = r.Vector3.zero }
end
RS.Bushfox = object("Folder")
RS.Sporeling = object("Folder")
RS.Golem = object("Folder")
for i, key in { "Griffin", "Antler", "Stalker" } do
	RS[key] = object("Folder")
	nodes["Egg" .. (i + 3)].Transparency = 1
end
nodes.Egg3.Transparency = 1
nodes.Egg1.Transparency = 0
env.RaycastParams = {
	new = function()
		return {}
	end,
}
env.task = {
	spawn = function(fn)
		fn()
	end,
}
env.script = { Parent = f }
env.warn = function(...)
	error(table.concat({ ... }, " "))
end
function class:Destroy()
	count -= 1
end
local mock = {
	load = function()
		return {}
	end,
	create = function(_, scale)
		count += 1
		local part = object("MeshPart")
		part.Position = r.Vector3.zero
		part.CFrame = r.CFrame.identity
		return { offset = r.CFrame.identity, part = part, scale = scale }
	end,
	animate = function(_, clip)
		shown[clip] = true
	end,
}
env.require = function(mod)
	if mod == f.Pasture then
		return run(mod)
	end
	if mod == RS.Bloom.Catalog then
		return C
	end
	return mock
end
local actors = luau.load(f.Companions.Source, { debugName = "Companions", environment = env })()
local fox = actors[2]
local root = object("Root")
root.Position = r.Vector3.new(0, 4, 18)
root.CFrame = r.CFrame.new(root.Position)
player.Character.HumanoidRootPart = root
root.Spirit = object("BillboardGui")
root.Spirit.Parent = root
player.attrs.Familiar = 21
present(0)
assert(count == 2 and root.Spirit.Enabled == false)
for _, n in { 6, 11, 19, 30 } do
	present(n)
end
present(0, 20)
root.Position = r.Vector3.new(-24, 4, -131)
root.CFrame = r.CFrame.new(root.Position)
nodes.Egg2.Transparency = 0
present(0)
fox.changed(nil, p, 2, nil)
present(0)
fox.changed(nil, p, 0, 2)
present(0)
fox.changed({ pets = { ["2"] = { stage = 0 } } }, p, 0, nil)
present(0, 1.7)
for _, clip in { "Idle", "Excited", "Capture", "Hatch", "Evolve", "Walk", "Follow", "Run", "Sleep", "Fleet" } do
	assert(shown[clip], clip)
end
player.attrs.Familiar = 0
present(0, 5)
assert(root.Spirit.Enabled and count == 2)
player.attrs.Familiar = 11
actors[1].changed(nil, { equip = 1 }, 0, nil, "Shell blocked the guardian")
present(0)
assert(shown.Shell and count == 3)
nodes.Egg3.Transparency = 0
player.attrs.Familiar = 31
player.attrs.BloomTime = now
present(0)
assert(shown.Bloom and count == 4)
do
	local prev = root.Position
	for i, home in { "Aerie", "Crown", "Shadowfen" } do
		local id = i + 3
		local clip = ({ "Gust", "Bloom", "Shell" })[i]
		local egg = nodes["Egg" .. id]
		root.Position = nodes[home].Position + r.Vector3.yAxis * 3
		root.CFrame = r.CFrame.new(root.Position)
		player.attrs.Familiar = 0
		present(0, 4)
		local before = count
		egg.Transparency = 0
		present(0)
		assert(count == before + 1, home)
		player.attrs.Familiar = id * 10 + 1
		player.attrs[clip .. "Time"] = now
		if id == 6 then
			actors[id].changed(nil, { equip = id }, 0, nil, "Shell blocked the fire!")
		end
		shown[clip] = nil
		present(0)
		assert(count == before + 2 and shown[clip], clip)
		egg.Transparency = 1
	end
	root.Position = prev
	root.CFrame = r.CFrame.new(prev)
end
print("Griffin, Antler and Stalker perches, followers and ability reactions passed")
print("Embedded golem controller: forest perch, follower and Bloom response passed")
print("Embedded frog controller: pond, follower and shell reaction passed")
print("Embedded Bushfox controller: ten motion states, culling and portrait fallback passed with simulated actors")

do
	local anchor = nodes.Plot5
	player.attrs.Familiar = 0
	root.Position = anchor.Position + r.Vector3.yAxis * 3
	root.CFrame = r.CFrame.new(root.Position)
	present(0)
	local prior = count
	local slots = { anchor, nodes.Display5_2, nodes.Display5_3 }
	for i, part in slots do
		part.attrs.Familiar = i * 10 + 1
		part.Spirit = { Parent = part }
	end
	table.clear(shown)
	for frame = 1, 170 do
		present(0, 0.1)
		assert(count == prior + 3)
		for _, part in slots do
			assert(part.Spirit.Enabled == false)
		end
	end
	assert(shown.Walk and shown.Run and shown.Idle)
	for _, part in slots do
		part.attrs.Familiar = 0
	end
	present(0)
	assert(count == prior)
	print("Garden: three concurrent mesh actors walk, run, rest and release their slots")
end
-- Traverse every path through the seven shared bulkheads.
local route = run(f.Route)
local V = r.Vector3.new
local function walk(pos, goal, dest)
	pos *= V(1, 0, 1)
	goal *= V(1, 0, 1)
	for k = 1, 880 do
		if (pos - goal).Magnitude < 2 then
			return
		end
		local aim = route.waypoint(pos, dest, goal, "End", false, 7)
		local delta = aim - pos
		assert(delta.Magnitude > 0)
		pos += delta.Unit * math.min(1.7, delta.Magnitude)
		for j = 1, 7 do
			if math.abs(-pos.Z - C.gate(j)) < 3 then
				assert(math.abs(pos.X) < 11, "Gate obstruction " .. j .. " " .. tostring(pos))
			end
		end
	end
	error("Route did not converge " .. tostring(goal))
end
for n = 1, 29 do
	if n == 19 then
		continue
	end
	local pos = nodes["Egg" .. n].Position
	for m = 1, 29 do
		if m == 19 then
			continue
		end
		walk(pos, nodes["Egg" .. m].Position, C.realm(m))
	end
	walk(nodes.Plot1.Position, pos, C.realm(n))
	walk(pos, nodes.Plot6.Position, 0)
end
print("Compass: 784 nest pairs and 56 plot routes passed through the bulkheads")
