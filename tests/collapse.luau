-- Feed the client the real tags, sector numbers, damage levels and transforms
-- from the saved place. Stub only the mutable renderer, clock and emitters.
local r = require("@lune/roblox")
local d = r.deserializePlace(require("@lune/fs").readFile("SaveAnEgg.rbxl"))
local luau = require("@lune/luau")
local f = d.StarterPlayer.StarterPlayerScripts.Bloom
local C = luau.load(d.ReplicatedStorage.Bloom.Catalog.Source)()
local function stub(part)
	local attrs = part:GetAttributes()
	return {
		Position = part.CFrame.Position,
		CFrame = part.CFrame,
		Transparency = part.Transparency,
		bind = part.CFrame,
		opacity = part.Transparency,
		attrs = attrs,
		Sign = {},
		Pulse = {},
		Soot = {},
		Fuel = {},
		GetAttribute = function(self, k)
			return attrs[k]
		end,
		FindFirstChild = function(self, k)
			return self[k]
		end,
	}
end
local nodes = {}
for i = 1, 7 do
	local k = "Door" .. i
	nodes[k] = stub(d.Workspace.Bloomwake.Nodes[k])
end
local tagged = { Breakaway = {}, Beacon = {}, Furnace = {} }
local additions, removals = {}, {}
local firstCrack, firstLeaf
local kinds = {}
for _, o in d.Workspace.Bloomwake:GetDescendants() do
	if o:IsA("BasePart") then
		local item
		for _, tag in o:GetTags() do
			if tagged[tag] then
				item = item or stub(o)
				table.insert(tagged[tag], item)
				if tag == "Breakaway" then
					local a = item.attrs
					assert(a.Sector >= 1 and a.Sector <= 7)
					kinds[a.Motion] = true
					if a.Sector == 1 and a.Slide then
						if a.Damage == 1 then
							firstCrack = item
						elseif not a.Damage then
							firstLeaf = item
						end
					end
				end
			end
		end
	end
end
assert(#tagged.Breakaway > 1000 and #tagged.Beacon >= 14 and #tagged.Furnace >= 7)
assert(kinds.Roof and kinds.Window and kinds.Wall and kinds.Gate and kinds.Sign)
local sound, played, beams, signs = {}, {}, {}, {}
function sound.play(name)
	played[name] = (played[name] or 0) + 1
end
local cs = {}
function cs:GetTagged(key)
	return tagged[key]
end
function cs:GetInstanceAddedSignal(key)
	return {
		Connect = function(_, cb)
			additions[key] = cb
		end,
	}
end
function cs:GetInstanceRemovedSignal(key)
	return {
		Connect = function(_, cb)
			removals[key] = cb
		end,
	}
end
local services = { ReplicatedStorage = d.ReplicatedStorage, CollectionService = cs }
local emitted = 0
local env = {
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	script = { Parent = f },
	workspace = { Bloomwake = { Nodes = nodes } },
	Instance = {
		new = function(name)
			local v = {
				Emit = function(_, n)
					emitted += n
				end,
			}
			if name == "Part" then
				table.insert(beams, v)
			elseif name == "BillboardGui" then
				table.insert(signs, v)
			end
			return v
		end,
	},
	require = function(m)
		return if m.Name == "Catalog" then C else sound
	end,
}
for _, k in
	{ "Vector3", "CFrame", "Vector2", "NumberRange", "NumberSequence", "ColorSequence", "Color3", "UDim2", "Enum" }
do
	env[k] = r[k]
end
local apply = luau.load(f.Collapse.Source, { environment = env })()
local function step(elapsed, reduced)
	local t = elapsed + 1000
	local _, phase, left = C.clock(t, 1000)
	apply(t, r.Vector3.zero, { reduced = reduced or false }, left, phase)
end
local function moved()
	local n = 0
	for _, p in tagged.Breakaway do
		if (p.bind.Position - p.CFrame.Position).Magnitude > 0.0001 then
			n += 1
		end
	end
	return n
end
step(0)
assert(moved() == 0)
local attrs = nodes.Door1.attrs
attrs.Health = 6
attrs.Damage = 6
attrs.Impact = 1001
step(1.11)
assert(firstCrack.Transparency == 0 and firstLeaf.CFrame ~= firstLeaf.bind and signs[1].Enabled and played.Impact == 1)
step(1.82)
assert(not signs[1].Enabled and moved() == 0)
attrs.Health = 0
attrs.Impact = 1002
step(2.2)
step(3)
assert(firstLeaf.Transparency == 1 and played.Break == 1)
step(256)
step(266)
step(276)
step(282)
assert(played.Alarm == 4 and moved() > 1000)
step(284)
assert(played.Buckling == 1)
step(286)
assert(nodes.Door1.LocalTransparencyModifier == 1 and not nodes.Door1.Sign.Enabled)
step(287)
local first = moved()
assert(first > 0 and first < #tagged.Breakaway)
step(289.9)
assert(moved() > first)
local old = tagged.Breakaway[1]
removals.Breakaway(old)
local late = table.clone(old)
late.CFrame = old.bind
late.Transparency = old.opacity
additions.Breakaway(late)
step(289.9)
assert(late.CFrame == old.CFrame)
removals.Breakaway(late)
old.CFrame = old.bind
old.Transparency = old.opacity
additions.Breakaway(old)
step(292.99)
assert(played.GlassFall == 1 and played.GroundHit == 1)
assert(moved() == #tagged.Breakaway and played.Collapse == 1 and played.Explosion and emitted > 0)
step(293)
step(296.5)
assert(beams[1].Transparency < 0.5 and played.Rebuild == 1 and moved() < #tagged.Breakaway)
attrs.Health = C.durability[1]
attrs.Impact = 0
step(300)
assert(
	moved() == 0
		and beams[1].Transparency == 1
		and nodes.Door1.Sign.Enabled
		and nodes.Door1.LocalTransparencyModifier == 0
)
for _, p in tagged.Breakaway do
	assert(p.CFrame == p.bind and p.Transparency == p.opacity)
end
local count = emitted
step(586, true)
step(592, true)
step(597, true)
assert(moved() == 0 and count == emitted and beams[1].Transparency == 1)
step(600, true)
assert(moved() == 0 and firstCrack.Transparency == 1)
print(
	"Embedded collapse:",
	#tagged.Breakaway,
	"parts, shared hits, late streaming, alarms, full restoration and reduced motion passed"
)
