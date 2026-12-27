local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local bytes = fs.readFile("SaveAnEgg.rbxl")
assert(bytes:sub(1, 8) == "<roblox!" and #bytes > 10000)
local d = r.deserializePlace(bytes)
local nodes = d.Workspace.Bloomwake.Nodes
local cam = d.Workspace.CurrentCamera
assert(cam and cam.CameraType == r.Enum.CameraType.Custom)
assert(cam.CFrame.LookVector:Dot((r.Vector3.new(0, 22, -89) - cam.CFrame.Position).Unit) > 0.9999)
local board = nodes.Board.Sign
assert(board:IsA("SurfaceGui") and board.Face == r.Enum.NormalId.Back and board.Clock.Text == "4:46")
for i = 1, 7 do
	assert(board["Lab" .. i]:IsA("Frame"))
end
print("Place opening: custom camera aimed at ARK 07 and seven-segment rescue board passed")
local scripts, parts, prompts, remotes, bases = 0, 0, 0, 0, 0
local roots = {
	[d.ServerScriptService.Bloom:GetFullName()] = "server",
	[d.ReplicatedStorage.Bloom:GetFullName()] = "shared",
	[d.StarterPlayer.StarterPlayerScripts.Bloom:GetFullName()] = "client",
}
for _, o in d:GetDescendants() do
	assert(
		not table.find(
			{ "Transit", "Pet rim", "Pet halo", "Owner crest", "Laurel rim", "Garden pool", "Anther", "Projector" },
			o.Name
		),
		o.Name
	)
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
		assert(o.ActionText ~= "Travel")
		prompts += 1
	elseif o:IsA("RemoteEvent") then
		remotes += 1
	end
end
print("Counts", scripts, prompts)
assert(scripts == 24 and prompts == 59 and remotes == 2 and bases == 1)
assert(d.Workspace.StreamingEnabled and nodes.ModelStreamingMode == r.Enum.ModelStreamingMode.Persistent)
assert(not d.ServerScriptService.Bloom.Main.Disabled)
assert(not d.StarterPlayer.StarterPlayerScripts.Bloom.Main.Disabled)
assert(d.StarterPlayer.StarterPlayerScripts.ClassName == "StarterPlayerScripts")
for id = 1, 29 do
	if id == 19 then
		continue
	end
	local egg = nodes["Egg" .. id]
	assert(egg:GetAttribute("Nest") == id and egg.Interact.Enabled and egg.Interact.MaxActivationDistance == 9)
	assert(egg.CFrame.Position.Magnitude > 100)
end
for n = 1, 6 do
	local p = nodes["Plot" .. n]
	assert(p.Sign.Title.Text == "Vacant" and p.Transparency == 1 and not p.CanCollide)
	for k = 2, 3 do
		local slot = nodes["Display" .. n .. "_" .. k]
		assert(slot.Transparency == 1 and slot.CFrame == p.CFrame and not slot.CanCollide)
	end
	assert(not nodes:FindFirstChild("Collect" .. n))
	for _, key in { "Sprint", "Tempo" } do
		local anchor = nodes[key .. n]
		assert(anchor.Transparency == 1 and not anchor.CanCollide and #anchor:GetChildren() == 0)
		assert(anchor:GetAttribute("Plot") == n and math.abs(anchor.CFrame.Position.X) < 36)
		local kit = d.ReplicatedStorage.Equipment[key]
		assert(kit.Interact.HoldDuration == 0 and kit.Interact.KeyboardKeyCode == r.Enum.KeyCode.E)
		for _, piece in kit:GetChildren() do
			if piece:IsA("BasePart") then
				local cf = anchor.CFrame * piece.CFrame
				assert(math.abs(cf.Position.X) < 37 and math.abs(cf.Position.Z - p.CFrame.Position.Z) < 16)
			end
		end
	end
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

-- Sample every half stud of the exposed perimeter including both shoulders,
-- and all vertical edges on the lab run. The first bulkhead is the entrance.
for _, o in d.Workspace:GetDescendants() do
	assert(
		not o:GetAttribute("Equipment")
			and o.Name ~= "Heavy bag"
			and o.Name ~= "Training pad"
			and o.Name ~= "Belt cleat"
	)
end
print("Privacy: 12 empty markers, 2 private templates and 0 public exercise parts passed")
local hull = d.Workspace.Bloomwake.Hull
assert(hull.ModelStreamingMode == r.Enum.ModelStreamingMode.Persistent)
local barriers = hull:GetChildren()
local function protected(x, z)
	for _, wall in barriers do
		local delta = wall.CFrame.Position - r.Vector3.new(x, 0, z)
		if math.abs(delta.X) <= wall.Size.X / 2 and math.abs(delta.Z) <= wall.Size.Z / 2 then
			assert(
				wall.CanCollide and wall.Anchored and delta.Y - wall.Size.Y / 2 <= 0 and delta.Y + wall.Size.Y / 2 >= 45
			)
			return
		end
	end
	error("Unprotected edge at " .. x .. " " .. z)
end
for n = -194, 194 do
	local x = n / 2
	protected(x, 97)
	if math.abs(x) >= 59 then
		protected(x, -89)
	end
	if math.abs(x) <= 60 then
		protected(x, -873)
	end
end
for _, sign in { -1, 1 } do
	for j = -178, 194 do
		protected(97 * sign, j / 2)
	end
	for j = 178, 1746 do
		protected(60 * sign, -j / 2)
	end
end
for i = 1, 29 do
	if i ~= 19 then
		local q = nodes["Egg" .. i].Interact
		assert(q.ActionText == "Save" and q.ObjectText == "" and q.KeyboardKeyCode == r.Enum.KeyCode.E)
	end
end
print("Boundary: continuous persistent barriers along plaza and labs plus 28 compact rescue prompts passed")
local crowns, lights, rails = 0, 0, 0
for _, o in d.Workspace.Bloomwake:GetDescendants() do
	if o:HasTag("WindTree") then
		assert(o:IsA("Model") and o.PrimaryPart and o.PrimaryPart.Anchored and o.PrimaryPart.Parent == o)
		crowns += 1
	elseif o.Name == "Gate lantern" then
		lights += 1
	elseif o.Name == "Cross rail" then
		rails += 1
	end
end
print("Canopies, gate lanterns and crossed rails", crowns, lights, rails)
assert(crowns >= 12 and lights == 12 and rails >= 180)
