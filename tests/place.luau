local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local bytes = fs.readFile("StealACreature.rbxl")
assert(bytes:sub(1, 8) == "<roblox!" and #bytes > 10000)
local d = r.deserializePlace(bytes)
local nodes = d.Workspace.Bloomwake.Nodes
local scripts, parts, prompts, remotes, bases = 0, 0, 0, 0, 0
local roots = {
	[d.ServerScriptService.Bloom:GetFullName()] = "server",
	[d.ReplicatedStorage.Bloom:GetFullName()] = "shared",
	[d.StarterPlayer.StarterPlayerScripts.Bloom:GetFullName()] = "client",
}
for _, o in d:GetDescendants() do
	if o:IsA("LuaSourceContainer") then
		local folder = assert(roots[o.Parent:GetFullName()])
		local suffix = if o.ClassName == "ModuleScript" then "" else "." .. folder
		local source = fs.readFile("src/" .. folder .. "/" .. o.Name .. suffix .. ".luau")
		assert(o.Source == source, o:GetFullName())
		assert(luau.compile(source))
		scripts += 1
	elseif o:IsA("BasePart") then
		parts += 1
		assert(o.Anchored and o.CFrame.Position.Magnitude < 980)
		if o:IsA("SpawnLocation") then
			bases += 1
			assert(o.Enabled and o.Neutral)
		end
	elseif o:IsA("ProximityPrompt") then
		prompts += 1
	elseif o:IsA("RemoteEvent") then
		remotes += 1
	end
end
print("Counts",scripts,prompts)
assert(scripts == 22 and prompts == 64 and remotes == 2 and bases == 1)
assert(d.Workspace.StreamingEnabled and nodes.ModelStreamingMode == r.Enum.ModelStreamingMode.Persistent)
assert(not d.ServerScriptService.Bloom.Main.Disabled)
assert(not d.StarterPlayer.StarterPlayerScripts.Bloom.Main.Disabled)
assert(d.StarterPlayer.StarterPlayerScripts.ClassName == "StarterPlayerScripts")
for id=1,29 do
	if id==19 then continue end
	local egg = nodes["Egg" .. id]
	assert(egg:GetAttribute("Nest") == id and egg.Interact.Enabled and egg.Interact.MaxActivationDistance == 9)
	assert(egg.CFrame.Position.Magnitude > 100)
end
for n = 1, 6 do
	assert(nodes["Plot" .. n].Sign.Title.Text == "Vacant")
end
print(
	"Place readback:",
	#bytes,
	"bytes,",
	parts,
	"parts,",
	scripts,
	"verified scripts,",
	prompts,
	"prompts,",
	remotes,
	"remotes"
)
