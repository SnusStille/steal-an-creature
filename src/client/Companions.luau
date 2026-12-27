-- Optional 3D presentation. Every reward, inventory state and movement check
-- remains server-side and works on devices without editable mesh capacity.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Mesh = require(script.Parent:WaitForChild("Skin"))
local pasture = require(script.Parent:WaitForChild("Pasture"))
local player = Players.LocalPlayer
local nodes = workspace:WaitForChild("Bloomwake"):WaitForChild("Nodes")
local C = require(RS.Bloom.Catalog)
local function controller(species, assetName, homes)
	local Fox = {}
	local sizeFactor = if species == 4 then 0.79 elseif species == 5 then 0.84 else 1
	local keyName = tostring(species)
	local shieldAt = -100
	local asset, portrait
	local actors = {}
	local reduced = false
	local pop, flash, sceneAt = 0, 0, 0
	local lastCarry = 0
	local function clock()
		return workspace:GetServerTimeNow()
	end
	local function matches(style)
		return math.floor((style or 0) % 1000 / 10) == species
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
	local function pose(key, scale, root, clip, seconds, tag, aura, variant, speed)
		scale *= sizeFactor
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
		if actor.variant ~= variant then
			actor.variant = variant
			actor.part.Color = if variant and variant > 1
				then Color3.new(1, 1, 1):Lerp(Color3.fromHex(C.tints[variant]), 0.52)
				else Color3.new(1, 1, 1)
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
		if speed and (clip == "Walk" or clip == "Follow" or clip == "Run" or clip == "Fleet") then
			local pace = if clip == "Walk" then 6 elseif clip == "Follow" then 12 elseif clip == "Fleet" then 32 else 19
			actor.gaitTime = (actor.gaitTime or 0)
				+ math.clamp(now - (actor.lastBeat or now), 0, 0.12) * math.clamp(speed / pace, 0.72, 1.42)
			seconds = actor.gaitTime
		else
			actor.gaitTime = 0
		end
		actor.lastBeat = now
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
	function Fox.clearPreview()
		portrait = nil
	end
	function Fox.preview(box, fallback, study)
		if not asset then
			return
		end
		local ok, err = pcall(function()
			local actor =
				Mesh.create(asset, if species == 4 or species == 5 then 0.74 elseif species == 6 then 0.93 else 1)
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
			warn(assetName .. " preview unavailable", err)
			return nil
		end
		return portrait
	end

	function Fox.changed(old, p, id, found, msg)
		if
			(species == 1 or species == 6)
			and p.equip == species
			and msg
			and string.find(msg, "Shell blocked", 1, true)
		then
			shieldAt = clock()
		end
		reduced = p.reduced
		if found == species then
			pop = clock()
		end
		if old and old.pets[keyName] and p.pets[keyName] and old.pets[keyName].stage < p.pets[keyName].stage then
			flash = clock()
		end
		if id == species and lastCarry ~= species then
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
		for _, home in homes do
			local den = nodes:FindFirstChild(home)
			if den then
				local dist = (den.Position - here).Magnitude
				if
					dist < 78 and (home == "Guide" or nodes["Egg" .. species].Transparency < 0.5 or t - sceneAt < 1.15)
				then
					local point = den.Position + Vector3.yAxis * 0.25
					local target = Vector3.new(here.X, point.Y, here.Z)
					local look = if dist < 18 and (point - target).Magnitude > 1 then target else point + Vector3.zAxis
					local clip = if home ~= "Guide" and t - sceneAt < 1.15
						then "Capture"
						elseif dist < 8 then "Excited"
						elseif home ~= "Guide" and dist > 25 then "Sleep"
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
			if root and (matches(style) or reveal or evolve) and (here - root.Position).Magnitude < 76 then
				local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
				local current = actors[plr]
				local still = if current then current.still or t else t
				if speed > 1 then
					still = t
				end
				local clip = if reveal
					then "Hatch"
					elseif evolve then "Evolve"
					elseif species == 5 and t - (plr:GetAttribute("ShelterTime") or -100) < 1.38 then "Bloom"
					elseif plr == player and t - shieldAt < 1.38 then "Shell"
					elseif
						(species == 3 or species == 5)
						and speed <= 1
						and t - (plr:GetAttribute("BloomTime") or -100) < 1.98
					then "Bloom"
					elseif species == 4 and t - (plr:GetAttribute("GustTime") or -100) < 1.38 then "Gust"
					elseif speed > 29 and species == 2 then "Fleet"
					elseif speed > 15 then "Run"
					elseif speed > 9 then "Follow"
					elseif speed > 1 then "Walk"
					elseif t - still > 18 then "Sleep"
					else "Idle"
				local tag = if matches(style) then root:FindFirstChild("Spirit") else nil
				local scale = if matches(style) then 0.52 + 0.098 * (style % 10) else 0.71
				if matches(style) then
					scale *= (plr:GetAttribute("SizePct") or 100) / 100
				end
				local goal = position(root)
				if not matches(style) then
					goal *= CFrame.new(5, 0, 0)
				end
				pose(
					plr,
					scale,
					goal,
					clip,
					nil,
					tag,
					style >= 1000,
					if matches(style) then plr:GetAttribute("Variant") else nil,
					speed
				)
				actors[plr].still = still
			end
		end
		for i = 1, C.plots do
			local anchor = nodes["Plot" .. i]
			if (anchor.Position - here).Magnitude >= 64 then
				continue
			end
			for k = 1, 3 do
				local slot = if k == 1 then anchor else nodes["Display" .. i .. "_" .. k]
				local style = slot:GetAttribute("Familiar") or 0
				if matches(style) then
					local goal, clip, speed = pasture(t, anchor.Position, i, k, reduced)
					-- Keep even giant tails clear of the fence on tight corners.
					local size = (slot:GetAttribute("SizePct") or 100) / 100
					local scale = math.min(1.34, (0.82 + 0.08 * (style % 10)) * math.sqrt(size))
					pose(
						slot,
						scale,
						goal,
						clip,
						nil,
						slot:FindFirstChild("Spirit"),
						style >= 1000,
						slot:GetAttribute("Variant"),
						speed
					)
				end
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
			return Mesh.load(RS:WaitForChild(assetName, 12))
		end)
		if not ok then
			warn(assetName .. " • 2D portraits active. Check Allow Mesh / Image APIs and client memory.", result)
			return
		end
		asset = result
		asset.label = C.species[species][1]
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
				warn(assetName .. " display paused", err)
			end
		end)
	end)
	return Fox
end
return {
	[2] = controller(2, "Bushfox", { "Guide", "Burrow" }),
	[1] = controller(1, "Sporeling", { "FrogPool" }),
	[3] = controller(3, "Golem", { "Heartwood" }),
	[4] = controller(4, "Griffin", { "Aerie" }),
	[5] = controller(5, "Antler", { "Crown" }),
	[6] = controller(6, "Stalker", { "Shadowfen" }),
}
