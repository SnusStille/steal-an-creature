-- Run the built server Script against deterministic stand-ins for engine events,
-- characters, time and in-memory Studio persistence. No physics or network.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local d = r.deserializePlace(fs.readFile("SaveAnEgg.rbxl"))
local V = r.Vector3.new
local function signal()
	local s = {}
	function s:Connect(fn)
		self.handler = fn
	end
	function s:fire(...)
		return self.handler(...)
	end
	return s
end
local world = d.Workspace.Bloomwake.Nodes
local nodes = { attrs = {} }
function nodes:SetAttribute(k, v)
	self.attrs[k] = v
end
function nodes:GetAttribute(k)
	return self.attrs[k]
end
for _, o in world:GetChildren() do
	if not o:IsA("BasePart") then
		continue
	end
	local p = {
		CFrame = o.CFrame,
		Position = o.CFrame.Position,
		GetAttribute = nodes.GetAttribute,
		SetAttribute = nodes.SetAttribute,
		attrs = {},
	}
	if o:FindFirstChild("Interact") then
		p.Interact = { Enabled = true, Triggered = signal(), TriggerEnded = signal() }
	end
	if o:FindFirstChild("Sign") then
		p.Sign = { Title = {} }
	end
	nodes[o.Name] = p
end
local players = {
	PlayerAdded = signal(),
	PlayerRemoving = signal(),
	GetPlayers = function()
		return {}
	end,
}
local heartbeat = signal()
local action = signal()
local now = 1000
local guid = 0
local data = {}
local services = {
	Players = players,
	RunService = {
		IsStudio = function()
			return true
		end,
		Heartbeat = heartbeat,
	},
	HttpService = {
		GenerateGUID = function()
			guid += 1
			return tostring(guid)
		end,
	},
	ReplicatedStorage = {
		Bloom = d.ReplicatedStorage.Bloom,
		Action = { OnServerEvent = action },
		Update = {
			FireClient = function(_, plr, p, egg, cd, plot, msg, found, seals, trade, lap)
				data[plr] = {
					nectar = p.nectar,
					strength = p.strength,
					tempo = p.tempo,
					sprint = p.sprint,
					amber = p.bag["3"],
					bank = p.bank,
					blessed = p.pets["1"] and p.pets["1"].blessed,
					sprintXP = p.sprintXP,
					slot = p.slots["1"],
					count = p.catches,
					egg = egg,
					cd = cd,
					plot = plot,
					boots = p.Boots,
					trail = p.trail,
					best = p.firefly,
					lap = lap and table.clone(lap),
					fox = p.pets["2"] and p.pets["2"].bonds,
				}
			end,
		},
	},
}
local env = {
	-- Burn the last available nest first so the fixed rescue route remains playable.
	math = setmetatable({
		random = function(n)
			return n
		end,
	}, { __index = math }),
	game = {
		GetService = function(_, k)
			return services[k]
		end,
		BindToClose = function(_, f)
			services.shutdown = f
		end,
	},
	workspace = {
		Bloomwake = { Nodes = nodes },
		GetServerTimeNow = function()
			return now
		end,
	},
	Vector3 = r.Vector3,
	CFrame = r.CFrame,
	Enum = r.Enum,
	Color3 = r.Color3,
	Instance = {
		new = function()
			return { SetAttribute = nodes.SetAttribute, attrs = {}, Destroy = function() end }
		end,
	},
	task = {
		spawn = function(fn, ...)
			fn(...)
		end,
		wait = function()
			error("Unexpected yield")
		end,
	},
}
local function run(m)
	local e = table.clone(env)
	e.script = m
	e.require = run
	return luau.load(m.Source, { debugName = m.Name, environment = e })()
end
run(d.ServerScriptService.Bloom.Main)
local function player(id)
	local root = setmetatable({ Anchored = false, Size = V(2, 2, 1), Position = V(0, 4, 18) }, {
		__newindex = function(self, key, value)
			if key == "CFrame" then
				self.Position = value.Position
			else
				rawset(self, key, value)
			end
		end,
	})
	local h = { Health = 100, HipHeight = 2, AutoRotate = true }
	local ch = {
		FindFirstChild = function()
			return root
		end,
		FindFirstChildOfClass = function()
			return h
		end,
	}
	local p = {
		UserId = id,
		DisplayName = "Player" .. id,
		Parent = players,
		Character = ch,
		root = root,
		humanoid = h,
		SetAttribute = nodes.SetAttribute,
		attrs = {},
		Kick = function(_, msg)
			error(msg)
		end,
	}
	players.PlayerAdded:fire(p)
	return p
end
local function tick()
	now += 0.1
	heartbeat:fire(0.1)
end
local a, b = player(10), player(20)
assert(data[a].plot ~= data[b].plot)
for _ = 1, 12 do
	tick()
end
local pickup = nodes.Egg1.Interact.Triggered
pickup:fire(a)
assert(data[a].egg == 0)
local function walk(plr, x, z)
	local target = V(x, 3, z)
	local start = plr.root.Position
	local steps = math.ceil((target - start).Magnitude / 1.58)
	for i = 1, steps do
		plr.root.Position = start:Lerp(target, i / steps)
		tick()
	end
end
nodes.Door1.Interact.Triggered:fire(a)
assert(nodes.Door1.attrs.Health == 12)
action:fire(a, "Workout", "Sprint")
assert(not a.root.Anchored)
local station = nodes.Sprint1.Position
walk(b, station.X, station.Z)
action:fire(b, "Workout", "Sprint")
assert(not b.root.Anchored and not nodes.Sprint1.attrs.Exercise)
for _, key in { "Sprint", "Tempo" } do
	local pad = nodes[key .. "1"]
	walk(a, pad.Position.X, pad.Position.Z)
	action:fire(a, "Workout", key)
	action:fire(a, "Workout", key)
	assert(a.attrs.Training == key and a.root.Anchored and pad.attrs.Exercise == a.attrs.WorkoutAt)
	for _ = 1, 47 do
		tick()
	end
	assert(data[a][string.lower(key)] == 0)
	for _ = 1, 7 do
		tick()
	end
	assert(data[a][string.lower(key)] == 1)
	action:fire(a, "EndWorkout")
	assert(a.attrs.Training == "" and not a.root.Anchored and not pad.attrs.Exercise)
end
assert(data[a].strength == 2 and data[b].strength == 1)
print("Embedded workout: remote denial, ownership, continuous server XP, cancellation and strength passed")
assert(not nodes.Transit)
walk(a, 0, -80)
walk(b, 0, -80)
nodes.Door1.Interact.Triggered:fire(a)
nodes.Door1.Interact.Triggered:fire(a)
assert(nodes.Door1.attrs.Health == 8)
nodes.Door1.Interact.Triggered:fire(b)
assert(nodes.Door1.attrs.Health == 5)
nodes.Door1.Interact.TriggerEnded:fire(a)
nodes.Door1.Interact.TriggerEnded:fire(b)
for _ = 1, 5 do
	tick()
end
assert(nodes.Door1.attrs.Health == 5)
nodes.Door1.Interact.Triggered:fire(a)
nodes.Door1.Interact.Triggered:fire(b)
assert(nodes.attrs.Depth == 1 and not nodes.Door1.CanCollide)
walk(a, 0, -109)
walk(b, 0, -109)
pickup:fire(a)
pickup:fire(b)
assert(data[a].egg == 1 and data[b].egg == 0 and not nodes.Egg1.Interact.Enabled)
assert(nodes.Egg1.attrs.ReadyAt == now + 12)
local size1 = nodes.Egg1.attrs.SizePct
assert(a.attrs.CarrySize == size1 and nodes.attrs.Sightings == 4)
assert(math.abs(nodes.Egg1.Size.Y - 4.7 * size1 / 100) < 0.001)
action:fire(a, "Dash")
assert(data[a].cd > now)
for i = 1, 38 do
	a.root.Position = V(0, 3, -109 + i * 1.7)
	tick()
end
assert(data[a].count == 1 and data[a].nectar == 15 and data[a].egg == 0 and data[a].blessed)
action:fire(a, "Buy", "Boots")
assert(data[a].boots == 1 and data[a].nectar == 0)
action:fire(b, "Buy", "Boots")
assert(data[b].boots == 0)
for _ = 1, 100 do
	tick()
end
assert(nodes.Egg1.Interact.Enabled and nodes.Egg1.attrs.ReadyAt == nil and data[a].nectar >= 1)
assert(nodes.Egg1.attrs.SizePct ~= size1)
pickup:fire(b)
assert(data[b].egg == 1)
b.root.Position = V(0, 4, 0)
tick()
assert(data[b].egg == 0 and data[b].count == 0)
players.PlayerRemoving:fire(a)
local c = player(10)
assert(data[c].plot == data[a].plot and data[c].boots == 1 and data[c].count == 1)
for _ = 1, 500 do
	tick()
end
assert(data[c].nectar >= 5)
-- Walk a second character along the actual route, then attempt the secret trail.
walk(c, 0, -103)
walk(c, -23, -122)
nodes.Egg2.Interact.Triggered:fire(c)
assert(data[c].egg == 2)
action:fire(c, "Dash")
walk(c, 0, -98)
walk(c, 0, -45)
assert(data[c].count == 2 and data[c].fox == 1)
action:fire(c, "Equip", 2)
nodes.Ember1.Interact.Triggered:fire(c)
assert(data[c].trail == 0)
walk(c, 0, -101)
for i = 1, 3 do
	local pos = nodes["Ember" .. i].Position
	walk(c, pos.X, pos.Z)
	nodes["Ember" .. i].Interact.Triggered:fire(c)
	assert(data[c].trail == i)
end
assert(data[c].fox == 2)
nodes.Ember3.Interact.Triggered:fire(c)
assert(data[c].fox == 2)
local startLap = nodes.Burrow.Interact.Triggered
startLap:fire(c)
assert(not data[c].lap)
local function atSite(part)
	walk(c, part.Position.X, part.Position.Z)
end
atSite(nodes.Burrow)
startLap:fire(c)
assert(data[c].lap.nextPoint == 1)
action:fire(c, "EndLap")
assert(not data[c].lap and not data[c].best)
startLap:fire(c)
assert(data[c].lap.start == now + 3)
action:fire(c, "Equip", 2)
for _ = 1, 31 do
	tick()
end
action:fire(c, "Dash")
assert(data[c].cd > now)
for i = 1, 3 do
	atSite(nodes["Ember" .. i])
	assert(data[c].lap.nextPoint == i + 1)
end
atSite(nodes.Burrow)
local time = data[c].best
assert(time and time > 30 and time < 100 and not data[c].lap and data[c].fox == 2)
startLap:fire(c)
assert(data[c].lap)
c.root.Position = V(0, 4, 0)
tick()
assert(not data[c].lap and data[c].best == time)
players.PlayerRemoving:fire(c)
local again = player(10)
assert(data[again].trail == 3 and data[again].fox == 2 and data[again].best == time)
print("Embedded Firefly Dash: denial, cancel, countdown, dash, four gates, reset and saved record passed")
print("Embedded server: nest 2, chase, equip, distance gate, all three lights, replay rejection and persistence passed")
for _ = 1, 10 do
	tick()
end
assert(data[again].slot == 1)
action:fire(again, "Place", 1)
action:fire(again, "Place", 2)
assert(data[again].tempo == 1 and data[again].sprint == 1)
assert(data[again].slot == 2 and data[again].strength == 2 and data[again].amber == 2)
walk(again, 0, -109)
walk(again, 25, -126)
nodes.Egg3.Interact.Triggered:fire(again)
assert(data[again].egg == 3)
walk(again, 17, -144)
nodes.Exit1.Interact.Triggered:fire(again)
tick()
assert(data[again].egg == 0 and data[again].count == 3 and data[again].amber == 3)
for _ = 1, 105 do
	tick()
end
local initial = data[again].nectar
for _ = 1, 102 do
	tick()
end
assert(data[again].nectar > initial and not data[again].bank)
walk(again, 0, -109)
assert(nodes.Egg6.attrs.Burnt and not nodes.Egg6.Interact.Enabled and not nodes.Egg6.attrs.Active)
while now < 1256 do
	tick()
end
assert(nodes.attrs.Phase == "Warning" and not nodes.Door1.attrs.MotherAlive and nodes.Door1.attrs.Temperature > 100)
while now < 1276 do
	tick()
end
assert(nodes.attrs.Phase == "Critical")
local new = player(91)
assert(nodes.attrs.Depth == 1 and data[new].count == 0)
while now < 1286 do
	tick()
end
assert(nodes.attrs.Phase == "Collapse" and again.root.Position.Z == 18 and not nodes.Egg1.Interact.Enabled)
local late = player(92)
while now < 1293 do
	tick()
end
assert(nodes.attrs.Phase == "Rebuilding")
while now < 1300 do
	tick()
end
assert(nodes.attrs.Round == 2 and nodes.attrs.Phase == "Open" and nodes.attrs.Depth == 0 and nodes.Door1.CanCollide)
assert(data[again].strength == 2 and data[again].amber == 3 and data[again].slot == 2 and data[again].count == 3)
assert(nodes.Egg1.Interact.Enabled and data[late].count == 0)
assert(
	nodes.attrs.Sightings == 8
		and nodes.Door1.attrs.MotherAlive
		and nodes.Door1.attrs.Temperature == 24
		and not nodes.Egg6.attrs.Burnt
)
walk(again, 0, -80)
nodes.Door1.Interact.Triggered:fire(again)
assert(nodes.Door1.attrs.Health == 8)
for _ = 1, 5 do
	tick()
end
assert(nodes.Door1.attrs.Health == 4)
nodes.Door1.Interact.TriggerEnded:fire(again)
for _ = 1, 5 do
	tick()
end
assert(nodes.Door1.attrs.Health == 4)
action:fire(again, "Sell", 3)
assert(data[again].amber == 3)
walk(again, nodes.Sell.Position.X, nodes.Sell.Position.Z)
for _ = 1, 7 do
	tick()
end
local balance = data[again].nectar
action:fire(again, "Sell", 3)
assert(data[again].amber == 2 and data[again].nectar == balance + 3)
print("Embedded Sell: remote sale denied, one amber sold at counter")
print("Embedded gym: distance, private training stations, hold to hit, release and persisted ranks passed")
print(
	"Embedded facility: cooperative door, training, EVAC, automatic payment, 300 seconds, mid-round arrivals, recall, reset and retention passed"
)
-- A cross-deadline rescue uses the state at delivery, not at pickup.
walk(again, 0, -80)
nodes.Door1.Interact.Triggered:fire(again)
assert(nodes.attrs.Depth == 1)
tick()
local deadline = nodes.Door1.attrs.MotherUntil
walk(new, 0, -109)
while now < deadline - 1.6 do
	tick()
end
assert(nodes.Door1.attrs.MotherAlive)
pickup:fire(new)
assert(data[new].egg == 1)
walk(new, 0, -43)
assert(not nodes.Door1.attrs.MotherAlive and not data[new].blessed and data[new].count == 1)
print("Embedded rescue: live blessing, loss in transit and successful orphan return passed")
local sprint = nodes["Sprint" .. data[again].plot].Position
walk(again, sprint.X, sprint.Z)
action:fire(again, "Workout", "Sprint")
for _ = 1, 16 do
	tick()
end
assert(again.root.Anchored)
local saved = data[again].sprintXP
again.humanoid.Health = 0
tick()
assert(not again.root.Anchored and again.attrs.Training == "" and again.humanoid.AutoRotate)
players.PlayerRemoving:fire(again)
local back = player(10)
assert(data[back].sprintXP == saved and data[back].sprint == 1)
tick()
walk(back, sprint.X, sprint.Z)
action:fire(back, "Workout", "Sprint")
assert(back.root.Anchored)
players.PlayerRemoving:fire(back)
assert(not back.root.Anchored and not nodes["Sprint" .. data[back].plot].attrs.Exercise)
print("Workout cleanup: death, player removal and partial XP on rejoin passed")
services.shutdown()
print(
	"Built server script: two simulated players, race, chase, income, invalid movement, rejoin, autosave and close passed"
)
