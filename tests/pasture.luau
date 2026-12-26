local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local place = r.deserializePlace(fs.readFile("SaveAnEgg.rbxl"))
local route = luau.load(
	place.StarterPlayer.StarterPlayerScripts.Bloom.Pasture.Source,
	{ environment = { Vector3 = r.Vector3, CFrame = r.CFrame } }
)()
local minimum, maximum = math.huge, 0
for plot = 1, 6 do
	local origin = place.Workspace.Bloomwake.Nodes["Plot" .. plot].CFrame.Position
	local last = {}
	local clips = {}
	for frame = 0, 3000 do
		local positions = {}
		for slot = 1, 3 do
			local cf, clip, speed = route(frame / 30, origin, plot, slot, false)
			clips[clip] = true
			local v = cf.Position
			maximum = math.max(maximum, (v - origin).Magnitude)
			assert(math.abs(v.Y - origin.Y) < 0.001 and cf.LookVector.Magnitude > 0.999 and speed < 24)
			for _, other in positions do
				minimum = math.min(minimum, (v - other).Magnitude)
			end
			if last[slot] then
				assert((last[slot] - v).Magnitude < 0.8)
			end
			positions[slot] = v
		end
		last = positions
	end
	for slot = 1, 3 do
		local cf = route(0, origin, plot, slot, true)
		assert(cf == route(100, origin, plot, slot, true))
	end
	assert(clips.Idle and clips.Walk and clips.Run)
end
print(
	string.format(
		"Garden routes: 18 residents over 100s, %.2f minimum separation, %.2f max radius, walk/run/rest and reduced motion",
		minimum,
		maximum
	)
)
assert(maximum < 12.5 and minimum > 7)
