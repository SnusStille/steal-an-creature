-- Optional 3D presentation. Every reward, inventory state and movement check
-- remains server-side and works on devices without editable mesh capacity.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Mesh = require(script.Parent:WaitForChild("BushfoxMesh"))
local player = Players.LocalPlayer
local nodes = workspace:WaitForChild("Bloomwake"):WaitForChild("Nodes")
local Fox = {}
local asset, portrait
local actors = {}
local reduced = false
local pop, flash, sceneAt = 0, 0, 0
local lastCarry = 0
local function clock()
	return workspace:GetServerTimeNow()
end
local function isFox(style)
	return math.floor((style or 0) % 1000 / 10) == 2
end
local function stop(key)
	local a = actors[key]
	if not a then
		return
	end
	if a.tag and a.tag.Parent then
		a.tag.Enabled = true
	end
	a.part:Destroy()
	actors[key] = nil
end
local function pose(key, scale, root, clip, seconds, tag, aura)
	local actor = actors[key]
	if actor and actor.scale ~= scale then
		stop(key)
		actor = nil
	end
	if not actor then
		actor = Mesh.create(asset, scale)
		actors[key] = actor
		actor.part.Parent = workspace
	end
	actor.seen = true
	actor.tag = tag
	if tag then
		tag.Enabled = false
	end
	if aura ~= actor.aura then
		actor.aura = aura
		if actor.glow then
			actor.glow:Destroy()
			actor.glow = nil
		end
		if aura then
			local glow = Instance.new("Highlight")
			glow.FillTransparency = 0.92
			glow.OutlineTransparency = 0.25
			glow.FillColor = Color3.fromHex("FF98A9")
			glow.OutlineColor = Color3.fromHex("FFB7DD")
			glow.DepthMode = Enum.HighlightDepthMode.Occluded
			glow.Parent = actor.part
			actor.glow = glow
		end
	end
	local now = clock()
	if actor.clip ~= clip then
		actor.clip = clip
		actor.started = now
	end
	if not root then
		return
	end
	local goal = root * actor.offset
	actor.part.CFrame = if reduced or (actor.part.Position - goal.Position).Magnitude > 10
		then goal
		else actor.part.CFrame:Lerp(goal, 0.48)
	if reduced then
		clip = "Idle"
	end
	Mesh.animate(actor, clip, if reduced then 0 else seconds or (now - actor.started), if reduced then 1 else 0.68)
end

-- Show a real 3D study in the journal. The camera stays fixed as the portrait turns.
function Fox.preview(box, fallback, study)
	if not asset then
		return
	end
	local ok, err = pcall(function()
		local actor = Mesh.create(asset, 1)
		local view = Instance.new("ViewportFrame")
		view.Size = UDim2.fromScale(1, 1)
		view.BackgroundTransparency = 1
		view.Ambient = Color3.fromRGB(180, 184, 199)
		view.LightColor = Color3.fromRGB(255, 244, 218)
		view.LightDirection = Vector3.new(-0.6, -1, 0.4)
		local world = Instance.new("WorldModel")
		world.Parent = view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		camera.CFrame = CFrame.lookAt(Vector3.new(5, 2, -9.6), Vector3.zero)
		camera.Parent = view
		view.CurrentCamera = camera
		actor.part.CFrame = CFrame.identity
		actor.part.Parent = world
		view.Parent = box
		fallback.Visible = false
		portrait = { model = actor, view = view, angle = 0, study = study, clip = "Idle", start = clock() }
	end)
	if not ok then
		warn("Bushfox preview unavailable", err)
		return nil
	end
	return portrait
end

function Fox.changed(old, p, id, found)
	reduced = p.reduced
	if found == 2 then
		pop = clock()
	end
	if old and old.pets["2"] and p.pets["2"] and old.pets["2"].stage < p.pets["2"].stage then
		flash = clock()
	end
	if id == 2 and lastCarry ~= 2 then
		sceneAt = clock()
	end
	lastCarry = id
end

local ground

local function position(root)
	local v = root.CFrame * Vector3.new(3.2, 0, 2.4)
	local floor = workspace:Raycast(v + Vector3.yAxis * 3, -Vector3.yAxis * 16, ground)
	local foot = Vector3.new(v.X, if floor then floor.Position.Y else v.Y - 3, v.Z)
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.01 then
		look = Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(foot, foot + look)
end
local function update(t, localRoot)
	if portrait then
		if not portrait.view:IsDescendantOf(game) then
			portrait = nil
		elseif not reduced then
			portrait.model.part.CFrame =
				CFrame.Angles(0, if portrait.study then portrait.angle else math.sin(t * 0.92) * 0.55, 0)
			Mesh.animate(portrait.model, portrait.clip, t - portrait.start, 1)
		end
	end
	if not localRoot then
		for k in actors do
			stop(k)
		end
		return
	end
	local here = localRoot.Position
	for _, a in actors do
		a.seen = false
	end
	for _, home in { "Guide", "Burrow" } do
		local den = nodes:FindFirstChild(home)
		if den then
			local dist = (den.Position - here).Magnitude
			if dist < 78 and (home == "Guide" or nodes.Egg2.Transparency < 0.5 or t - sceneAt < 1.15) then
				local point = den.Position + Vector3.yAxis * 0.25
				local target = Vector3.new(here.X, point.Y, here.Z)
				local look = if dist < 18 and (point - target).Magnitude > 1 then target else point + Vector3.zAxis
				local clip = if home == "Burrow" and t - sceneAt < 1.15
					then "Capture"
					elseif dist < 8 then "Excited"
					elseif home == "Burrow" and dist > 25 then "Sleep"
					else "Idle"
				pose(
					den,
					if home == "Guide" then 1.04 else 1.18,
					CFrame.lookAt(point, look),
					clip,
					nil,
					den:FindFirstChild("Spirit")
				)
			end
		end
	end
	for _, plr in Players:GetPlayers() do
		local style = plr:GetAttribute("Familiar") or 0
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		local reveal = plr == player and t - pop < 1.58
		local evolve = plr == player and t - flash < 2.39
		if root and (isFox(style) or reveal or evolve) and (here - root.Position).Magnitude < 76 then
			local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
			local current = actors[plr]
			local still = if current then current.still or t else t
			if speed > 1 then
				still = t
			end
			local clip = if reveal
				then "Hatch"
				elseif evolve then "Evolve"
				elseif speed > 24 then "Fleet"
				elseif speed > 15 then "Run"
				elseif speed > 9 then "Follow"
				elseif speed > 1 then "Walk"
				elseif t - still > 18 then "Sleep"
				else "Idle"
			local tag = if isFox(style) then root:FindFirstChild("Spirit") else nil
			local scale = if isFox(style) then 0.52 + 0.098 * (style % 10) else 0.71
			pose(plr, scale, position(root), clip, nil, tag, style >= 1000)
			actors[plr].still = still
		end
	end
	for i = 1, 6 do
		local plot = nodes["Plot" .. i]
		local style = plot:GetAttribute("Familiar") or 0
		if isFox(style) and (plot.Position - here).Magnitude < 49 then
			local v = plot.Position + Vector3.yAxis * 0.12
			local goal = CFrame.lookAt(v, Vector3.new(0, v.Y, 0))
			pose(plot, 0.74, goal, "Idle", nil, plot:FindFirstChild("Spirit"), style >= 1000)
		end
	end
	for key, a in actors do
		if not a.seen then
			stop(key)
		end
	end
end
task.spawn(function()
	ground = RaycastParams.new()
	ground.FilterType = Enum.RaycastFilterType.Include
	ground.FilterDescendantsInstances = { workspace.Bloomwake }
	ground.RespectCanCollide = true
	local ok, result = pcall(function()
		return Mesh.load(RS:WaitForChild("Bushfox", 12))
	end)
	if not ok then
		warn("Mossy Bushfox: 2D portraits active. Check Allow Mesh / Image APIs and client memory.", result)
		return
	end
	asset = result
	local elapsed = 0
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < (if reduced then 0.075 else 0.043) then
			return
		end
		elapsed = 0
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local active, err = pcall(update, clock(), root)
		if not active then
			conn:Disconnect()
			for k in actors do
				stop(k)
			end
			warn("Bushfox display paused", err)
		end
	end)
end)
return Fox
