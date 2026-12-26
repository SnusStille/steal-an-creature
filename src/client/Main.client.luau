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
local companions = require(script.Parent:WaitForChild("Companions"))
local Route = require(script.Parent:WaitForChild("Route"))
local inventory = require(script.Parent:WaitForChild("Collections"))
local audio = require(script.Parent:WaitForChild("AudioMix"))
local collapse = require(script.Parent:WaitForChild("Collapse"))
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
hud.Name = "Wallet"
local hudScale = new("UIScale", hud, {})
W.icon(hud, "Money", 7, 5, 28)
W.icon(hud, 2, 188, 5, 28)
local wallet = text(hud, "ARK 07", 37, 5, 151, 27, 17, "FFE182", true)
local muscle = text(hud, "Power", 219, 5, 130, 27, 17, "C3FF8B", true)
local quest = text(hud, "Opening journal…", 14, 31, 327, 38, 15, "E4FEF3", true)
local event = frame(canvas, 0, 10, 206, 64)
event.AnchorPoint = Vector2.new(1, 0)
event.Position = UDim2.new(1, -12, 0, 10)
event.Name = "Countdown"
local eventScale = new("UIScale", event, {})
local timer = text(event, "", 0, 4, 206, 28, 20, "FFEDAC")
local timeBar = frame(event, 9, 55, 188, 5, "9AFF72", 3)
local courseHUD = frame(canvas, 0, 0, 254, 51, "214C8F")
courseHUD.AnchorPoint = Vector2.new(0.5, 1)
courseHUD.Position = UDim2.new(0.5, 0, 1, -82)
local courseText = text(courseHUD, "", 3, 1, 248, 33, 16)
local healthBar = frame(courseHUD, 8, 36, 238, 8, "FFD262", 4)
courseHUD.Visible = false

local goal = text(event, "", 4, 27, 198, 30, 13)
local compass = frame(canvas, 0, 0, 212, 42, "172E40")
compass.AnchorPoint = Vector2.new(0.5, 0)
compass.Name = "Compass"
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
panel.Name = "FieldKit"
local panelScale = new("UIScale", panel, {})
local keys = new("Frame", canvas, { Name = "Shortcuts", BackgroundTransparency = 1, Size = px(126, 260) })
local keysScale = new("UIScale", keys, {})
local p, carrying, charge, plot = nil, 0, 0, 0
local seals = { 0, 0, 0 }
local tracked, lap = nil, nil
local page, selected = "Journal", 1
local render, open
local journalButton = button(keys, "Journal", 0, 0, 121, 45, function()
	open("Journal")
end)
local cancel = button(keys, "End run", 0, 0, 121, 45, function()
	send("EndLap")
end, "FFAB98")
cancel.Visible = false
local title = text(panel, "", 20, 10, 349, 38, 19, nil, true)
local menuClock = frame(panel, 375, 10, 140, 38, "193F88", 11)
local menuTime = text(menuClock, "", 0, 0, 140, 38, 16, "FFF0AB")
menuTime.Name = "MenuClock"
local body = new("Frame", panel, { Size = px(560, 266), Position = px(16, 112), BackgroundTransparency = 1 })
local openKeys = {}
for n, label in { "Pets", "Bag", "Market", "Options" } do
	local b = button(keys, label, 0, 52 * n, 121, 43, function()
		open(label)
	end, ({ "86DCFF", "FFD47A", "B7FA63", "C9B5FF" })[n])
	openKeys[n] = b
end
local function clearPage()
	for _, actor in companions do
		actor.clearPreview()
	end
	body:ClearAllChildren()
end
for _, b in { journalButton, table.unpack(openKeys) } do
	new("UIPadding", b, { PaddingLeft = UDim.new(0, 23) })
	W.icon(b, b.Text, -19, 8, 26)
end
local function close()
	if panel.Visible then
		audio.play("Close", nil, 0.82)
	end
	panel.Visible = false
	clearPage()
	keys.Visible = true
	Gui.SelectedObject = nil
	hud.Visible = true
	event.Visible = true
	dash.Visible = true
end
local cross = button(panel, "×", 526, 10, 48, 38, close, "FF5059")
cross.TextSize = 29
cross.TextColor3 = hex("FFFFFF")
local offer = {}
local tabs = {}
for i, name in { "Journal", "Pets", "Bag", "Market", "DNA Lab", "Map", "Trade", "Options" } do
	tabs[name] = button(panel, name, 14 + (i - 1) * 71, 59, 65, 40, function()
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

local serial = 0
local function announce(msg, id)
	serial += 1
	local n = serial
	icon:ClearAllChildren()
	if id then
		draw(icon, id, 1, false)
		if p.sound then
			audio.play(if C.species[id][2] >= 5 then "Rare" else "Discover")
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
local function portrait(parent, id, x, y, w, pet, small)
	local box = new("Frame", parent, { Size = px(w, w * 13 / 15), Position = px(x, y), BackgroundTransparency = 1 })
	local tag = draw(box, id, if pet then pet.stage else 1, pet and pet.aura)
	if companions[id] and not small then
		companions[id].preview(box, tag)
	end
end
local function study()
	local pane = frame(body, 0, 0, 306, 266, "294650")
	local mat = new("Frame", pane, { Size = px(280, 244), Position = px(13, 11), BackgroundTransparency = 1 })
	local art = draw(mat, selected, 1, false)
	local model = companions[selected].preview(mat, art, true)
	text(body, C.species[selected][1], 317, 4, 236, 36, 23, "FFECBF")
	text(
		body,
		if selected == 2 then "UNCOMMON    /    FLEET" else "COMMON    /    SHELL",
		317,
		40,
		236,
		26,
		14,
		"89E9C0"
	)
	if model then
		local tracks = {
			"Idle",
			"Walk",
			"Run",
			"Sleep",
			"Excited",
			"Follow",
			if selected == 2 then "Fleet" else "Shell",
			"Capture",
			"Hatch",
			"Evolve",
		}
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
	local group = C.departments[realm]
	local name = if realm == 8 then "DNA Lab" else C.realms[realm].name
	button(body, "‹", 0, 0, 46, 40, function()
		selected = C.departments[(realm + 6) % 8 + 1][1]
		render()
	end, "AFDCEF")
	local have, total = C.completion(p, realm)
	text(body, name, 46, 0, 202, 23, 16)
	text(
		body,
		if realm == 8
			then "Hybrid research"
			elseif have == total then "★  Plot crest earned"
			else have .. "/" .. total .. "  •  Earn a plot crest",
		46,
		21,
		202,
		19,
		12,
		"FFED99"
	)
	button(body, "›", 248, 0, 46, 40, function()
		selected = C.departments[realm % 8 + 1][1]
		render()
	end, "AFDCEF")
	for n, id in group do
		local x, y = (n - 1) % 3 * 99, 49 + math.floor((n - 1) / 3) * 110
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
	if companions[selected] then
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
				elseif selected >= 28 then name
					.. " • "
					.. (if selected == 28 then "20%" else "8%")
					.. " per round. "
					.. (
						if nodes["Egg" .. selected]:GetAttribute("Active")
							then "Available now!"
							else "Currently absent."
					)
				else name .. ". 100% on rescue. Mutations: 6% standard rounds, 30% event rounds.",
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
	if cost and (p.bag["5"] or 0) >= 2 then
		cost -= 10
	end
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
	for i, realm in C.realms do
		local x = (i - 1) % 4 * 141
		local y = math.floor((i - 1) / 4) * 70
		local box = frame(body, x, y, 133, 63, "1B374B", 11)
		local opened = i <= (nodes:GetAttribute("Depth") or 0)
		text(box, realm.name, 1, 1, 131, 25, 14, realm.color)
		button(box, if opened then "Track lab" else "Track gate", 5, 26, 123, 32, function()
			selected = C.departments[i][1]
			tracked = selected
			close()
		end, if opened then "95F25C" else "ABCDFE")
	end
	button(body, "Transit", 425, 72, 129, 59, function()
		tracked = "Transit"
		close()
	end, "FFD875")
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
		"52% standard • six events at 8% each. Mutations 6% or 30%. Titan bonus +30 for two rescues during pollen rain.",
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
	button(body, "Music   " .. (p.music or 50) .. "%", 8, 111, 267, 49, function()
		send("Music")
	end, "8ADFFF")
	button(body, "Effects   " .. (p.fx or 75) .. "%", 285, 111, 267, 49, function()
		send("Effects")
	end, "8ADFFF")
	text(body, "Accessibility & audio", 12, 0, 536, 40, 22)
	button(body, "Reduced motion    /    " .. (if p.reduced then "On" else "Off"), 8, 52, 267, 48, function()
		send("Reduced")
	end)
	button(body, "Sound effects    /    " .. (if p.sound then "On" else "Off"), 285, 52, 267, 48, function()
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
	Pets = function()
		inventory.pets(
			body,
			p,
			selected,
			function(id)
				selected = id
				render()
			end,
			portrait,
			send,
			render,
			function(id)
				selected = id
				open(if companions[id] then "Study" else "Journal")
			end
		)
	end,
	Bag = function()
		inventory.bag(body, p, send, render)
	end,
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
	clearPage()
	title.Text = page .. "    /    " .. p.nectar .. " nectar    •    " .. C.count(p) .. "/" .. #C.species
	for name, b in tabs do
		b.BackgroundColor3 = hex(if name == page then "8CF344" else "9FDDFF")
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
	audio.play("Open", nil, 1.3)
	if not p.reduced and not panel.Visible then
		panel.Position = UDim2.fromScale(0.5, 0.53)
		Tween:Create(panel, TweenInfo.new(0.16), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	end
	page = name
	panel.Visible = true
	hud.Visible = false
	keys.Visible = false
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
	local scale = math.clamp(math.min((w - 34) / 565, (h - 16) / 296), 0.45, 1)
	local compact = h < 510 and w >= 545
	keys.Position = px(12, 21 + 74 * scale)
	local keyWidth = if compact then 101 else 121
	keysScale.Scale = if compact then math.clamp((w - 207) / 535, 0.60, 0.94) else math.clamp((h - 148) / 384, 0.68, 1)
	journalButton.Size = px(keyWidth, 43)
	for i, key in openKeys do
		key.Size = px(keyWidth, 43)
		key.Position = if compact then px(i * (keyWidth + 6), 0) else px(0, 52 * i)
	end
	hudScale.Scale = scale
	eventScale.Scale = scale
	compassScale.Scale = if compact
		then 0.8
		else math.min(math.max(scale, 0.8), math.max(0.55, (w - 41 - 121 * keysScale.Scale) / 212))
	panelScale.Scale = math.clamp(math.min((w - 18) / 592, (h - 12) / 396), 0.36, 1.25)
	toastScale.Scale = math.min(1, (w - 12) / 374)
	compass.Position = if compact
		then UDim2.new(1, -99, 0, 22 + 74 * scale)
		else UDim2.new(
			0,
			math.max(w / 2, 24 + 121 * keysScale.Scale + 106 * compassScale.Scale),
			0,
			19 + 78 * scale
		)
	dash.Size = px(if w < 460 then 110 else 142, if w < 460 then 44 else 52)
end
canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
-- Wind up during the native hold prompt. Apply only a local animation layer
-- between Animator updates. Damage and rewards come from the server.
local gesture
local offsets = {}
local function restorePose()
	for joint, base in offsets do
		if joint.Parent then
			joint.Transform = base
		end
	end
	table.clear(offsets)
end
RunService.PreAnimation:Connect(restorePose)
RunService.PreSimulation:Connect(function()
	if not gesture then
		return
	end
	local age = workspace:GetServerTimeNow() - gesture.at
	local u = age / gesture.impact
	if u > 2.25 or not p or p.reduced or player.Character ~= gesture.character then
		gesture = nil
		return
	end
	local pose = if u <= 1 then 0.5 - 0.5 * math.cos(math.pi * u) else 0.5 + 0.5 * math.cos(math.pi * (u - 1) / 1.25)
	for _, joint in gesture.joints do
		local original = joint.Transform
		offsets[joint] = original
		-- C0 puts R6 and R15 shoulders in different local spaces.
		local axes = joint.C0.Rotation
		local a = if gesture.training then 1.94 * pose else 1.38 * pose - 0.34 * math.sin(math.min(1, u) * math.pi)
		local aim = axes:Inverse() * CFrame.Angles(a, 0, -0.08 * pose) * axes
		joint.Transform = original:Lerp(aim, math.min(1, pose * 2.7))
	end
end)
local function windup(part, training)
	local prompt = part:WaitForChild("Interact")
	prompt.PromptButtonHoldBegan:Connect(function(who)
		if who ~= player or not p or lap or carrying > 0 or panel.Visible or not player.Character then
			return
		end
		if not training then
			audio.play("Punch", nil, 0.75)
		end
		if p.reduced then
			return
		end
		local character = player.Character
		local joints = {}
		for _, name in { "RightShoulder", "Right Shoulder", "LeftShoulder", "Left Shoulder" } do
			if not training and name:sub(1, 4) == "Left" then
				break
			end
			local joint = character:FindFirstChild(name, true)
			if joint and joint:IsA("Motor6D") then
				table.insert(joints, joint)
			end
		end
		gesture = {
			at = workspace:GetServerTimeNow(),
			impact = math.max(0.08, prompt.HoldDuration),
			training = training,
			joints = joints,
			character = character,
		}
	end)
end
windup(nodes.Train, true)
for i = 1, 7 do
	windup(nodes["Door" .. i], false)
end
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
		announce("Follow the compass to nest 2 • left of gate 01")
	end
end)
update.OnClientEvent:Connect(function(data, id, cd, slot, msg, discovery, progress, exchangeState, race, combo)
	offer = exchangeState or {}
	local old = p
	local finished = lap and not race
	lap = race
	cancel.Visible = lap ~= nil
	journalButton.Visible = not lap and id == 0
	W.reduced = data.reduced
	for _, b in openKeys do
		b.Visible = journalButton.Visible
	end
	if old then
		if id ~= 0 and carrying == 0 then
			audio.play("Rescue")
		end
		if data.strength ~= old.strength then
			audio.play("Train")
		end
		if data.nectar < old.nectar then
			local cue = "Upgrade"
			for k, item in data.pets do
				if old.pets[k] and item.stage > old.pets[k].stage then
					cue = "Evolve"
					break
				end
			end
			audio.play(cue)
		end
		if old.bank and data.bank < old.bank then
			audio.play("Collect")
		end
		if msg and msg:find("On display") then
			audio.play("Place")
		end
	end
	nodes.Burrow.Interact.Enabled = not lap and data.trail == 3 and data.equip == 2 and id == 0
	for i = 1, 3 do
		nodes["Ember" .. i].Interact.Enabled = not lap and id == 0 and i > (data.trail or 0)
	end
	for _, companion in companions do
		companion.changed(old, data, id, discovery, msg)
	end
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
	wallet.Text = p.nectar .. "   +" .. C.income(p) .. "/10s"
	muscle.Text = (p.strength or 1) .. " STR" .. (if (combo or 0) > 1 then "  x" .. combo else "")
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
		title.Text = page .. "    /    " .. p.nectar .. " nectar    •    " .. C.count(p) .. "/" .. #C.species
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
	local epoch = nodes:GetAttribute("Epoch") or t
	local round, phase, left = C.clock(t, epoch)
	local countdown = math.ceil(if left <= 0 then C.round.rise + C.round.fall + left else left)
	timer.Text = (if left <= 0 then phase else "Collapse")
		.. "  "
		.. string.format("%d:%02d", math.floor(countdown / 60), countdown % 60)
	event.BackgroundColor3 = hex(
		if left <= 0
			then "784CCC"
			elseif left <= C.round.critical then "FD3449"
			elseif left <= C.round.warn then "E87827"
			else "1266C5"
	)
	menuTime.Text = timer.Text
	menuClock.BackgroundColor3 = event.BackgroundColor3
	timeBar.Size =
		px(188 * math.clamp(if left <= 0 then -left / (C.round.fall + C.round.rise) else left / C.round.open, 0, 1), 5)
	timeBar.BackgroundColor3 = hex(if left <= 0 then "76F5FF" elseif left <= C.round.warn then "FFE878" else "9AFF72")
	local variant = C.events[nodes:GetAttribute("Weather") or 1]
	local total = nodes:GetAttribute("Contributions") or 0
	local pollen = if total >= C.goal then "Titan calmed" else "Titan " .. total .. "/" .. C.goal
	goal.Text = if left <= 0
		then "Shelter active"
		elseif left <= C.round.warn then "EVACUATE NOW"
		elseif active and math.floor(t / 5) % 2 == 0 then pollen .. " • " .. seconds .. "s"
		else variant .. "  •  " .. (round + 1)
	local board = nodes.Board.Sign
	local opened = nodes:GetAttribute("Depth") or 0
	local special = {}
	if nodes.Egg29:GetAttribute("Active") then
		table.insert(special, "Seraph in Sky")
	end
	if nodes.Egg28:GetAttribute("Active") then
		table.insert(special, "Lynx in Void")
	end
	board.Title.Text = "ROUND " .. (round + 1) .. "   /   " .. string.upper(variant)
	board.Clock.Text = string.format("%d:%02d", math.floor(countdown / 60), countdown % 60)
	board.Clock.TextColor3 = hex(
		if left <= 0
			then "92EBFF"
			elseif left <= C.round.critical then "FF7569"
			elseif left <= C.round.warn then "FFD361"
			else "FFFCE5"
	)
	board.Notice.Text = if left <= 0
		then "STAY CLEAR   /   " .. string.upper(phase)
		elseif left <= C.round.warn then "GET TO AN EVAC PAD!"
		elseif opened == 7 then "ALL LABS OPEN"
		else "NEXT   /   " .. string.upper(C.realms[opened + 1].name)
	board.Discovery.Text = if left <= 0
		then "Your collection is safe"
		elseif #special > 0 then table.concat(special, "   •   ")
		elseif active then pollen .. "   /   " .. seconds .. "s"
		else "Train at the weights   •   Strike together"
	for i = 1, 7 do
		board["Lab" .. i].BackgroundTransparency = if left > 0 and i <= opened then 0 else 0.78
	end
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
	audio.tick(p, t, root.Position, left, phase)
	collapse(t, root.Position, p, left, phase)
	local depth = opened
	local gate = nodes:FindFirstChild("Door" .. (depth + 1))
	local closeGate = gate and (gate.Position - root.Position).Magnitude < 26
	courseHUD.Visible = not panel.Visible
		and not toast.Visible
		and not lap
		and carrying == 0
		and left > 0
		and closeGate == true
	if courseHUD.Visible then
		local hp = gate:GetAttribute("Health") or C.durability[depth + 1]
		courseText.Text = C.realms[depth + 1].name .. "  •  " .. hp .. " HP"
		healthBar.Size = px(238 * hp / C.durability[depth + 1], 8)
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
	if left <= 0 then
		target = nodes.Heart.Position
		name = "Sanctuary"
		quest.Text = if phase == "Collapse" then "Safety recall • collection secure" else "Rebuilding the seven labs"
	elseif lap or (carrying == 0 and tracked == "Den") then
		destination = 1
		local step = if lap then lap.nextPoint else 4
		target = if step == 4 then nodes.Burrow.Position else nodes["Ember" .. step].Position
		name = C.course[step]
		if lap then
			local elapsedRace = t - lap.start
			wallet.Text = if elapsedRace < 0
				then "Start in " .. math.ceil(-elapsedRace)
				else string.format("%.1fs  /  %ds", elapsedRace, C.lapLimit)
			muscle.Text = (step - 1) .. " / 3 lights"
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
		if realm == 1 and pos.Z > -125 then
			target = nodes.Heart.Position
			name = "Sanctuary"
		else
			target = nodes["Exit" .. realm].Position
			name = "EVAC"
			destination = realm
		end
		for _, g in nodes:GetChildren() do
			if g.Name == "Warden" and g:GetAttribute("Target") == player.UserId then
				local distance = math.floor((g.Position - pos).Magnitude)
				quest.Text = C.realms[realm].guardian .. " • " .. distance .. " st • " .. name
				quest.TextColor3 = hex(if distance < 12 then "FF9985" else "FFF2C1")
				break
			end
		end
	elseif tracked == "Transit" then
		target = nodes.Transit.Position
		name = "Transit"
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
			for i = 1, #C.species do
				if i == 19 or nodes["Egg" .. i]:GetAttribute("Active") == false then
					continue
				end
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
		elseif C.sealed(id) and seals[realm] < 2 then
			target = nodes["Seal" .. realm .. "_" .. (seals[realm] + 1)].Position
			name = if seals[realm] == 0 then "Moon seal" else "Sun seal"
		else
			local egg = nodes["Egg" .. id]
			target = egg.Position
			local seconds = math.ceil((egg:GetAttribute("ReadyAt") or 0) - t)
			if seconds > 0 then
				waiting = seconds
			end
			name = "Nest " .. (table.find(C.departments[realm], id) or 1)
			if egg:GetAttribute("Active") == false then
				quest.Text = "This species is absent this round"
				name = "Rare chamber"
			end
		end
	end
	local final = target
	target, name = Route.waypoint(pos, destination, target, name, carrying > 0, depth)
	if left > 0 and depth < destination and carrying == 0 then
		quest.Text = if closeGate
			then "Strike together • " .. (2 + p.strength) .. " damage per hit"
			elseif depth == 0 then "Train at the weights • break gate 01"
			else "Break gate " .. (depth + 1) .. " • " .. C.realms[depth + 1].name
	end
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
		and (carrying > 0 or waiting ~= nil or delta.Magnitude > (if lap or tracked == "Den" then 4 else 7))
end)
