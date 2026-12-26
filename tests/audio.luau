-- Simulate Roblox sound handles. The test ID mapping stays out of the place.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local d = r.deserializePlace(fs.readFile("SaveAnEgg.rbxl"))
local luau = require("@lune/luau")
local bloom = d.ReplicatedStorage.Bloom
local C = luau.load(bloom.Catalog.Source)()
local handles, services = {}, { ReplicatedStorage = d.ReplicatedStorage, SoundService = {} }
local ids = {}
local codes = { "Plaza", "Explore", "Danger", "Restore" }
for i, name in codes do
	ids[name] = i
end
local env = {
	game = {
		GetService = function(_, k)
			return services[k]
		end,
	},
	require = function(m)
		return if m == bloom.Audio then ids else C
	end,
	Instance = {
		new = function(name)
			assert(name == "Sound")
			local h = {
				IsLoaded = true,
				TimeLength = 16,
				TimePosition = 0,
				Play = function(s)
					s.started = true
				end,
				Stop = function(s)
					s.started = false
				end,
			}
			table.insert(handles, h)
			return h
		end,
	},
}
local mix = luau.load(d.StarterPlayer.StarterPlayerScripts.Bloom.AudioMix.Source, { environment = env })()
local p = { music = 75, sound = true, fx = 100 }
local function check(left, lab, key)
	local t = 400 + C.round.open - left
	local pos = r.Vector3.new(0, 0, if lab then -100 else 18)
	local _, phase = C.clock(t, 400)
	for _ = 1, 60 do
		mix.tick(p, t, pos, left, phase)
	end
	for i, stem in codes do
		local h = handles[i]
		assert(h.Looped and h.started and h.SoundId == "rbxassetid://" .. i)
		assert(math.abs(h.TimePosition - t % 16) < 0.001)
		assert(math.abs(h.Volume - (if key == stem then 0.465 else 0)) < 0.001)
	end
end
check(C.round.open, false, "Plaza")
check(130, true, "Explore")
check(10, true, "Danger")
check(0, false, nil)
check(-9, false, "Restore")
p.music = 0
check(200, false, nil)
for i = 1, 24 do
	mix.play("fx" .. i)
end
assert(#handles == 16 and handles[5].started)
p.sound = false
check(190, true, nil)
for i = 5, 16 do
	assert(not handles[i].started)
end
local files = 0
for _, file in fs.readDir("assets/audio") do
	if file:sub(-4) == ".ogg" then
		local data = fs.readFile("assets/audio/" .. file)
		assert(data:sub(1, 4) == "OggS" and #data > 1000)
		files += 1
	end
end
assert(files == 32)
print(
	"Embedded mixer: 32 Ogg headers, 4 synchronized simulated stems, collapse silence, independent levels and 12-handle effects pool passed"
)
