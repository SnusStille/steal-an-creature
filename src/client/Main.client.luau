local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local player = Players.LocalPlayer
local C = require(RS:WaitForChild("Bloom"):WaitForChild("Catalog"))
local W = require(script.Parent:WaitForChild("Widgets"))
local draw = require(script.Parent:WaitForChild("Portrait"))
local action, update = RS:WaitForChild("Action"), RS:WaitForChild("Update")
local nodes = workspace:WaitForChild("Bloomwake"):WaitForChild("Nodes")
local Fox = require(script.Parent:WaitForChild("Bushfox"))
local Route = require(script.Parent:WaitForChild("Route"))
local new, frame, text, button = W.new, W.frame, W.text, W.button
local px = UDim2.fromOffset
local hex = Color3.fromHex
local gui = new("ScreenGui", player:WaitForChild("PlayerGui"), {
	Name = "Bloomwake",
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local canvas = new("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local hud = frame(canvas, 12, 10, 354, 74)
local hudScale = new("UIScale", hud, {})
local wallet = text(hud, "BLOOMWAKE", 14, 5, 329, 26, 17, "FFE182", true)
local quest = text(hud, "Opening journal…", 14, 31, 327, 38, 15, "E4FEF3", true)
local event = frame(canvas, 0, 10, 206, 64)
event.AnchorPoint = Vector2.new(1, 0)
event.Position = UDim2.new(1, -12, 0, 10)
local eventScale = new("UIScale", event, {})
local timer = text(event, "", 0, 6, 206, 23, 16, "FFCA8B")
local goal = text(event, "", 4, 27, 198, 30, 13)
local compass = frame(canvas, 0, 0, 212, 42, "172E40")
compass.AnchorPoint = Vector2.new(0.5, 0)
local compassScale = new("UIScale", compass, {})
local arrow = text(compass, "▲", 3, 2, 38, 38, 22, "81F6B2")
local marker = text(compass, "", 41, 3, 165, 36, 14)
local function send(cmd, id)
	action:FireServer(cmd, id)
end
local dash = button(canvas, "Dash", 0, 0, 142, 52, function()
	send("Dash")
end, "FFDD7A")
dash.AnchorPoint = Vector2.new(0.5, 1)
dash.Position = UDim2.new(0.5, 0, 1, -17)
local panel = frame(canvas, 0, 0, 592, 396, "102538", 22)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Visible = false
local panelScale = new("UIScale", panel, {})
new("UIStroke", panel, { Color = hex("417172"), Thickness = 2 })
local p, carrying, charge, plot = nil, 0, 0, 0
local seals = { 0, 0, 0 }
local tracked, lap = nil, nil
local page, selected = "Journal", 1
local render, open
local journalButton = button(hud, "Journal", 0, 81, 121, 45, function()
	open("Journal")
end)
local cancel = button(hud, "End run", 0, 81, 121, 45, function()
	send("EndLap")
end, "FFAB98")
cancel.Visible = false
local title = text(panel, "", 20, 10, 465, 38, 22, nil, true)
local body = new("Frame", panel, { Size = px(560, 266), Position = px(16, 112), BackgroundTransparency = 1 })
local function close()
	panel.Visible = false
	Gui.SelectedObject = nil
	hud.Visible = true
	event.Visible = true
	dash.Visible = true
end
button(panel, "×", 526, 10, 48, 38, close, "FFAC97")
local offer = {}
local tabs = {}
for i, name in { "Journal", "Market", "DNA Lab", "Map", "Trade", "Options" } do
	tabs[name] = button(panel, name, 16 + (i - 1) * 94, 59, 88, 40, function()
		open(name)
	end)
end
local toast = frame(canvas, 0, 0, 374, 76, "24435A")
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = UDim2.new(0.5, 0, 1, -81)
toast.Visible = false
local toastScale = new("UIScale", toast, {})
local notice = text(toast, "", 12, 0, 350, 76, 16, "FFE6A5")
local icon = new("Frame", toast, { Size = px(60, 52), Position = px(12, 12), BackgroundTransparency = 1 })
local sound = new("Sound", gui, { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.35 })
local serial = 0
local function announce(msg, id)
	serial += 1
	local n = serial
	icon:ClearAllChildren()
	if id then
		draw(icon, id, 1, false)
		if p.sound then
			sound:Play()
		end
	end
	notice.Position = px(if id then 76 else 12, 0)
	notice.Size = px(if id then 288 else 350, 76)
	notice.Text = msg
	toast.Visible = true
	if not p.reduced then
		toast.Position = UDim2.new(0.5, 0, 1, -67)
		Tween:Create(toast, TweenInfo.new(0.18), { Position = UDim2.new(0.5, 0, 1, -81) }):Play()
	end
	task.delay(2.6, function()
		if serial == n then
			toast.Visible = false
		end
	end)
end
local function portrait(parent, id, x, y, w, pet)
	local box = new("Frame", parent, { Size = px(w, w * 13 / 15), Position = px(x, y), BackgroundTransparency = 1 })
	local tag = draw(box, id, if pet then pet.stage else 1, pet and pet.aura)
	if id == 2 then
		Fox.preview(box, tag)
	end
end
local function study()
	local pane = frame(body, 0, 0, 306, 266, "294650")
	local mat = new("Frame", pane, { Size = px(280, 244), Position = px(13, 11), BackgroundTransparency = 1 })
	local art = draw(mat, 2, 1, false)
	local model = Fox.preview(mat, art, true)
	text(body, "Mossy Bushfox", 317, 4, 236, 36, 23, "FFECBF")
	text(body, "UNCOMMON    /    FLEET", 317, 40, 236, 26, 14, "89E9C0")
	if model then
		local tracks = { "Idle", "Walk", "Run", "Sleep", "Excited", "Follow", "Fleet", "Capture", "Hatch", "Evolve" }
		local i = 1
		local label = text(body, "Idle", 355, 86, 159, 38, 19)
		for _, side in { -1, 1 } do
			button(body, if side == -1 then "‹" else "›", if side == -1 then 316 else 514, 84, 42, 42, function()
				i = (i - 1 + side) % #tracks + 1
				model.clip = tracks[i]
				model.start = workspace:GetServerTimeNow()
				label.Text = model.clip
			end)
		end
		button(body, "Turn 45°", 317, 142, 236, 43, function()
			model.angle += math.pi / 4
			model.model.part.CFrame = CFrame.Angles(0, model.angle, 0)
		end, "9BDDFB")
		text(
			body,
			if p.reduced then "Motion paused in Options" else "Choose a movement",
			315,
			186,
			240,
			30,
			13,
			"BFDED3"
		)
	else
		text(
			body,
			"3D preview unavailable. Check Mesh / Image APIs or try again after loading.",
			322,
			71,
			230,
			124,
			16,
			"FFE6BE"
		)
	end
	button(body, "Back to journal", 317, 220, 236, 43, function()
		open("Journal")
	end, "FFDD7A")
end

local function journal()
	local species = C.species[selected]
	local pet = p.pets[tostring(selected)]
	local realm = C.realm(selected)
	local first = (realm - 1) * 6 + 1
	local name = if realm == 4 then "DNA Lab" else C.realms[realm].name
	button(body, "‹", 0, 0, 46, 40, function()
		selected = ((realm + 2) % 4) * 6 + 1
		render()
	end, "AFDCEF")
	text(body, name, 46, 0, 202, 40, 17)
	button(body, "›", 248, 0, 46, 40, function()
		selected = realm % 4 * 6 + 1
		render()
	end, "AFDCEF")
	for id = first, math.min(first + 5, #C.species) do
		local x, y = (id - first) % 3 * 99, 49 + math.floor((id - first) / 3) * 110
		local owned = p.pets[tostring(id)]
		local cell = button(body, "", x, y, 94, 105, function()
			selected = id
			render()
		end, if id == selected then "456A73" elseif owned then "295163" else "1C3749")
		if id == selected then
			new(
				"UIStroke",
				cell,
				{ Color = hex("FFE691"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
			)
		end
		portrait(cell, id, 17, 11, 60, owned)
		text(
			cell,
			if owned then C.stages[owned.stage] else "Unseen",
			0,
			70,
			94,
			27,
			13,
			if owned then "8CF6BA" else "B4C7D3"
		)
	end
	local info = frame(body, 304, 0, 256, 266, "1B374B")
	text(info, species[1], 6, 9, 244, 28, 21, "FFF2BF")
	text(
		info,
		C.rarity[species[2]] .. "  •  " .. (if selected == 2 and p.trail == 3 then "Fleet +" else species[3]),
		6,
		40,
		244,
		21,
		15,
		"89E9C0"
	)
	if selected == 2 then
		button(info, "Open 3D study", 12, 65, 232, 34, function()
			open("Study")
		end, "ADDAED")
	else
		text(info, C.abilities[species[3]], 8, 62, 240, 40, 14)
	end
	if not pet then
		text(
			info,
			if selected == 19
				then "Combine two adult DNA samples in the lab."
				else "Nest " .. (selected - first + 1) .. " in " .. name .. ". Guaranteed on safe return.",
			18,
			118,
			220,
			88,
			16
		)
		button(info, "Track this species", 12, 209, 232, 44, function()
			tracked = selected
			close()
		end)
		return
	end
	text(info, C.stages[pet.stage] .. "    /    Bond " .. pet.bonds, 7, 101, 242, 26, 16)
	button(info, if p.equip == selected then "Unequip" else "Equip", 12, 134, 232, 38, function()
		send("Equip", selected)
	end)
	local cost = C.evolution[pet.stage]
	if cost then
		button(info, "Evolve   •   " .. cost .. " nectar", 12, 178, 232, 37, function()
			send("Evolve", selected)
		end, "FFDA83")
	end
	if pet.bonds >= 3 then
		button(info, if pet.aura then "Hide aura" else "Rose aura", 12, 221, 232, 36, function()
			send("Aura", selected)
		end, "FFA8D4")
	elseif selected ~= 19 then
		text(info, "Bond 3 unlocks the rose aura", 10, 218, 236, 40, 13, "FFC4E1")
	end
end
local function market()
	for i, entry in
		{
			{ "Boots", "Trail boots", "+1 running speed" },
			{ "Habitat", "Habitat", "Extra income per stage" },
			{ "Lantern", "Mint lantern", "Light up your plot" },
		}
	do
		local row = frame(body, 0, (i - 1) * 90, 560, 81, "1B374B")
		local k = entry[1]
		local price = C.price[k][p[k] + 1]
		text(row, entry[2] .. "   /   " .. p[k] .. "/" .. #C.price[k], 18, 8, 325, 31, 20, "FFEDBD", true)
		text(row, entry[3], 18, 41, 320, 26, 15, nil, true)
		button(row, if price then "Buy  •  " .. price .. " nectar" else "Complete", 363, 16, 180, 48, function()
			send("Buy", k)
		end)
	end
end
local function lab()
	for i, id in { 2, 7, 19 } do
		local x = (i - 1) * 193
		local pet = p.pets[tostring(id)]
		local box = frame(body, x, 0, 174, 157, "1B374B")
		portrait(box, id, 49, 12, 75, pet)
		text(box, C.species[id][1], 0, 81, 174, 38, 16)
		text(
			box,
			if pet then C.stages[pet.stage] elseif i < 3 then "Need Adult" else "Hybrid",
			0,
			119,
			174,
			26,
			14,
			"83F3AF"
		)
		if i < 3 then
			text(body, if i == 1 then "+" else "=", x + 174, 56, 19, 32, 17)
		end
	end
	text(body, "Both parents stay with you. One guaranteed hybrid per journal.", 0, 165, 560, 41, 16)
	button(
		body,
		if p.pets["19"] then "Hybrid discovered" else "Fuse adult DNA   •   60 nectar",
		90,
		216,
		380,
		46,
		function()
			send("Fuse")
		end,
		"FFB9CD"
	)
end
local function map()
	for i, id in { 2, 1, 3 } do
		local realm = C.realms[id]
		local box = frame(body, (i - 1) * 190, 0, 180, 138, "1B374B")
		text(box, ({ "LEFT", "AHEAD", "RIGHT" })[i], 4, 9, 172, 26, 14, realm.color)
		text(box, realm.name, 4, 36, 172, 40, 17)
		text(
			box,
			if C.count(p) < realm.need then "Need " .. realm.need .. " species" else realm.guardian,
			6,
			76,
			168,
			26,
			14,
			realm.color
		)
		button(box, "Track gate", 10, 103, 160, 31, function()
			selected = (id - 1) * 6 + 1
			tracked = selected
			close()
		end)
	end
	local lights = p.trail or 0
	local hint = if p.firefly
		then string.format(
			"Firefly Dash   /   %s   •   Best %.1fs   /   Gold at 7.0s",
			C.medal(p.firefly),
			p.firefly / 10
		)
		elseif lights == 3 then "Firefly Dash    /    Run through all 3 lights and back in 30s"
		elseif not p.pets["2"] then "Bushfox trail    /    Bring home the egg from Forest nest 2"
		else "Bushfox trail    /    " .. lights .. " of 3    •    " .. C.course[lights + 1]
	text(body, hint, 4, 141, 552, 39, 15, "A5FFCF")
	text(
		body,
		"Bloom Titan   /   Every 5 min, bring home 2 eggs together in 90 s. Each online contributor earns 30 nectar once.",
		10,
		180,
		540,
		50,
		15,
		"FFDD98"
	)
	button(body, "Track plot " .. plot, 0, 231, 266, 36, function()
		tracked = 0
		close()
	end, "AADAFD")
	local follow = p.pets["2"]
	local label = if not follow
		then "Track Bushfox nest"
		elseif lights == 3 then (if p.equip == 2 then "Track Firefly Dash" else "Equip fox & track race")
		elseif p.equip == 2 then "Resume trail"
		else "Equip fox & follow"
	button(body, label, 279, 231, 281, 36, function()
		tracked = if lights == 3 then "Den" elseif follow then nil else 2
		if follow and p.equip ~= 2 then
			send("Equip", 2)
		end
		close()
	end)
end
local function options()
	text(body, "Choose your trail settings", 12, 0, 536, 48, 20)
	button(body, "Reduced motion    /    " .. (if p.reduced then "On" else "Off"), 80, 56, 400, 52, function()
		send("Reduced")
	end)
	button(body, "Discovery sound    /    " .. (if p.sound then "On" else "Off"), 80, 118, 400, 52, function()
		send("Sound")
	end)
	text(
		body,
		"Dash: Shift or R2    •    Journal: J or Y\nInteract: E or X    •    Close: B or J",
		15,
		187,
		530,
		70,
		16
	)
end
local function trade()
	local key = offer.token
	if offer.receive then
		text(body, "Exchange with @" .. offer.name, 0, 0, 560, 34, 19, "8EF4BF")
		for i, id in { offer.sample, offer.receive } do
			local x = (i - 1) * 284
			local box = frame(body, x, 40, 276, 88, "1B374B")
			portrait(box, id, 10, 16, 63)
			text(box, if i == 1 then "Give DNA sample" else "Receive +1 bond", 76, 6, 196, 30, 15, "FFDA83")
			text(box, C.species[id][1], 76, 36, 196, 46, 16)
		end
		text(
			body,
			"Only samples are used. You both keep your creatures. Both players must confirm.",
			10,
			135,
			540,
			58,
			16
		)
		button(body, if offer.accepted then "Waiting for partner" else "Confirm exchange", 0, 205, 320, 49, function()
			if not offer.accepted then
				send("Confirm", key)
			end
		end)
		button(body, "Cancel", 331, 205, 229, 49, function()
			send("Cancel", key)
		end, "FFA899")
		return
	end
	local label = if offer.sample then C.species[offer.sample][1] .. " DNA" else "Hatch an egg to collect DNA"
	text(body, label, 0, 8, 560, 35, 23, "FFDA83")
	text(
		body,
		"Each hatch replaces your free sample. Exchange it for +1 bond with another species you already own. Your pets stay safe. Unused samples expire when you leave.",
		24,
		51,
		512,
		94,
		16
	)
	if key then
		text(body, "Looking for a compatible player in the sanctuary…", 5, 148, 550, 40, 16, "A8FFF3")
		button(body, "Cancel search", 100, 201, 360, 50, function()
			send("Cancel", key)
		end, "FFB9CD")
	elseif offer.sample then
		button(body, "Find a partner in the sanctuary", 100, 201, 360, 50, function()
			send("List")
		end)
	end
end
local pages = {
	Study = study,
	Trade = trade,
	Journal = journal,
	Market = market,
	["DNA Lab"] = lab,
	Map = map,
	Options = options,
}
render = function()
	if not panel.Visible then
		return
	end
	local focus = Gui.SelectedObject
	if focus and focus:IsDescendantOf(body) then
		Gui.SelectedObject = tabs[page] or tabs.Journal
	end
	body:ClearAllChildren()
	title.Text = page .. "    /    " .. p.nectar .. " nectar    •    " .. C.count(p) .. "/19"
	for name, b in tabs do
		b.BackgroundColor3 = hex(if name == page then "80EDAF" else "9BBBC9")
	end
	pages[page]()
end
open = function(name)
	if not p or carrying ~= 0 or lap then
		return
	end
	if selected == 0 then
		selected = 1
	end
	page = name
	panel.Visible = true
	hud.Visible = false
	event.Visible = false
	dash.Visible = false
	compass.Visible = false
	render()
	if Input.GamepadEnabled then
		Gui.SelectedObject = tabs[page] or tabs.Journal
	end
end
local function resize()
	local w, h = canvas.AbsoluteSize.X, canvas.AbsoluteSize.Y
	local scale = math.clamp((w - 35) / 560, 0.52, 1)
	hudScale.Scale = scale
	eventScale.Scale = scale
	compassScale.Scale = math.max(scale, 0.8)
	panelScale.Scale = math.clamp(math.min((w - 18) / 592, (h - 12) / 396), 0.36, 1.25)
	toastScale.Scale = math.min(1, (w - 12) / 374)
	compass.Position = UDim2.new(0.5, if w < 470 then 36 else 0, 0, 14 + 78 * scale)
	dash.Size = px(if w < 460 then 110 else 142, if w < 460 then 44 else 52)
end
canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function toggle()
	if panel.Visible then
		close()
	else
		open("Journal")
	end
end
Input.InputBegan:Connect(function(input, consumed)
	local k = input.KeyCode
	if lap and k == Enum.KeyCode.ButtonB then
		send("EndLap")
		return
	end
	if k == Enum.KeyCode.ButtonB and panel.Visible then
		close()
		return
	end
	if consumed then
		return
	end
	if k == Enum.KeyCode.J or k == Enum.KeyCode.ButtonY then
		toggle()
	end
	if not panel.Visible and (k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.ButtonR2) then
		send("Dash")
	end
end)
for _, name in { "Market", "DNA Lab", "Journal" } do
	nodes:WaitForChild(name):WaitForChild("Interact").Triggered:Connect(function()
		open(name)
	end)
end
nodes:WaitForChild("Guide"):WaitForChild("Interact").Triggered:Connect(function()
	if p and carrying == 0 and not lap then
		tracked = 2
		close()
		announce("Follow the compass to nest 2 • left of the bridge")
	end
end)
update.OnClientEvent:Connect(function(data, id, cd, slot, msg, discovery, progress, exchangeState, race)
	offer = exchangeState or {}
	local old = p
	local finished = lap and not race
	lap = race
	cancel.Visible = lap ~= nil
	journalButton.Visible = not lap
	nodes.Burrow.Interact.Enabled = not lap and data.trail == 3 and data.equip == 2 and id == 0
	for i = 1, 3 do
		nodes["Ember" .. i].Interact.Enabled = not lap and id == 0 and i > (data.trail or 0)
	end
	Fox.changed(old, data, id, discovery)
	if old and old.equip ~= 2 and data.equip == 2 and tracked ~= "Den" then
		tracked = nil
	end
	if old and old.trail ~= data.trail then
		tracked = if data.trail == 3 then "Den" else nil
	end
	if lap or finished or (tracked == "Den" and data.equip ~= 2) then
		tracked = nil
	end
	seals = progress or seals
	p, carrying, charge, plot = data, id, cd, slot
	wallet.Text = p.nectar .. " nectar    •    +" .. C.income(p) .. " / 10s    •    " .. C.count(p) .. "/19"
	quest.Text = if id > 0 then "RUN!  " .. C.species[id][1] .. "  →  Sanctuary" else C.quest(p)
	quest.TextColor3 = hex(if id > 0 then "FFBCAA" else "E4FEF3")
	if (id > 0 or lap) and panel.Visible then
		close()
	end
	if discovery then
		selected = discovery
		tracked = nil
	end
	if msg then
		announce(msg, discovery)
	end
	if panel.Visible and old and not msg and old.nectar ~= p.nectar then
		title.Text = page .. "    /    " .. p.nectar .. " nectar    •    " .. C.count(p) .. "/19"
	else
		render()
	end
end)
task.spawn(function()
	while not p do
		send("Sync")
		task.wait(2)
	end
end)
local scenery = require(script.Parent.Scenery)
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.08 or not p then
		return
	end
	elapsed = 0
	local t = workspace:GetServerTimeNow()
	local active, seconds = C.event(t)
	timer.Text = (if active then "Titan  " else "Titan in  ")
		.. string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
	goal.Text = if active
		then "Shared hatches  " .. math.min(C.goal, nodes:GetAttribute("Contributions") or 0) .. "/" .. C.goal
		else "Dash beside a runner to help"
	dash.Text = if t < charge
		then string.format("Ready in %.1f", charge - t)
		elseif Input.TouchEnabled then "Dash"
		elseif Input.GamepadEnabled then "Dash   R2"
		else "Dash   Shift"
	dash.BackgroundColor3 = hex(if t < charge then "93B3BD" else "FFDD7A")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not workspace.CurrentCamera then
		return
	end
	local activeLight = if lap
		then lap.nextPoint
		elseif carrying ~= 0 then nil
		elseif tracked == "Den" then 4
		elseif not tracked and p.equip == 2 and (p.trail or 0) < 3 then (p.trail or 0) + 1
		else nil
	scenery(t, root.Position, p.reduced, activeLight, p.trail or 0, lap)
	local target, name
	local destination = 0
	local waiting
	local pos = root.Position
	local remaining
	if not lap and carrying == 0 then
		quest.Text = if tracked == 0
			then "Follow the compass to your plot"
			elseif tracked == 19 then "Follow the compass to the DNA Lab"
			elseif type(tracked) == "number" then "Tracking  •  " .. C.species[tracked][1]
			else C.quest(p)
	end
	if lap or (carrying == 0 and tracked == "Den") then
		destination = 1
		local step = if lap then lap.nextPoint else 4
		target = if step == 4 then nodes.Burrow.Position else nodes["Ember" .. step].Position
		name = C.course[step]
		if lap then
			local elapsedRace = t - lap.start
			timer.Text = if elapsedRace < 0
				then "Start in " .. math.ceil(-elapsedRace)
				else string.format("%.1fs   /   %ds", elapsedRace, C.lapLimit)
			goal.Text = if p.firefly
				then string.format("Best   %.1fs  •  %s", p.firefly / 10, C.medal(p.firefly))
				else "Gold 7.0s   /   Silver 9.5s"
			wallet.Text = "FIREFLY DASH    /    " .. (step - 1) .. " of 3 lights"
			quest.Text = if elapsedRace < 0
				then "Wait by the fox until GO"
				elseif step == 4 then "All lights!  Return to the den"
				else "GO!   Run through " .. name
			quest.TextColor3 = hex(if elapsedRace < 0 then "FFCB94" else "A1FFCD")
			if elapsedRace < 0 then
				dash.Text = "Get ready"
			end
		else
			quest.Text = "Firefly Dash  •  Start by the fox at the arch"
		end
	elseif carrying > 0 then
		local realm = C.realm(carrying)
		remaining = math.max(0, math.ceil(Vector3.new(pos.X, 0, pos.Z).Magnitude) - C.hatchRadius)
		target = nodes.Heart.Position
		name = "Sanctuary"
		for _, g in nodes:GetChildren() do
			if g.Name == "Warden" and g:GetAttribute("Target") == player.UserId then
				local distance = math.floor((g.Position - pos).Magnitude)
				quest.Text = C.realms[realm].guardian .. " • " .. distance .. " st behind!  Run home"
				quest.TextColor3 = hex(if distance < 12 then "FF9985" else "FFF2C1")
				break
			end
		end
	elseif tracked == 0 then
		target = nodes["Plot" .. plot].Position
		name = "My plot"
	elseif tracked == 19 then
		target = nodes["DNA Lab"].Position
		name = "DNA Lab"
	else
		local onTrail = not tracked and p.equip == 2 and (p.trail or 0) < 3
		local id = if onTrail then 2 else tracked or (if selected == 19 then 1 else selected)
		if not tracked and not onTrail and p.pets[tostring(id)] then
			for i = 1, 18 do
				if not p.pets[tostring(i)] and C.count(p) >= C.realms[C.realm(i)].need then
					id = i
					break
				end
			end
		end
		local realm = C.realm(id)
		destination = realm
		if onTrail then
			local nextLight = (p.trail or 0) + 1
			target = nodes["Ember" .. nextLight].Position
			name = C.course[nextLight]
		elseif id % 6 == 0 and seals[realm] < 2 then
			target = nodes["Seal" .. realm .. "_" .. (seals[realm] + 1)].Position
			name = if seals[realm] == 0 then "Moon seal" else "Sun seal"
		else
			local egg = nodes["Egg" .. id]
			target = egg.Position
			local seconds = math.ceil((egg:GetAttribute("ReadyAt") or 0) - t)
			if seconds > 0 then
				waiting = seconds
			end
			name = "Nest " .. ((id - 1) % 6 + 1)
		end
	end
	local final = target
	target, name = Route.waypoint(pos, destination, target, name, carrying > 0)
	if target ~= final then
		waiting = nil
	end
	local delta = (target - pos) * Vector3.new(1, 0, 1)
	local look = workspace.CurrentCamera.CFrame.LookVector
	arrow.Rotation = math.deg(math.atan2(delta.X * -look.Z + delta.Z * look.X, delta.X * look.X + delta.Z * look.Z))
	marker.Text = if waiting
		then name .. "  •  Ready in " .. waiting .. "s"
		else name .. "   •   " .. (remaining or math.ceil(delta.Magnitude)) .. " st"
	compass.Visible = not panel.Visible
		and (
			carrying > 0
			or waiting ~= nil
			or delta.Magnitude > (if lap or (carrying == 0 and tracked == "Den") then 4 else 7)
		)
end)
