local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Gui = game:GetService("GuiService")
local prompts = game:GetService("ProximityPromptService")
local previousPrompts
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
local hud = frame(canvas, 12, 10, 242, 41, "173954", 15)
hud.Name = "Wallet"
local income = text(hud, "", 82, 23, 85, 16, 12, "9DFF9C", true)
local hudScale = new("UIScale", hud, {})
W.icon(hud, "Money", 57, 7, 26)
W.icon(hud, 2, 164, 7, 26)
local wallet = text(hud, "0", 86, 2, 78, 22, 16, "FFE184", true)
local muscle = text(hud, "1", 192, 4, 48, 33, 16, "BCFFA1", true)
local event = frame(canvas, 0, 10, 146, 41, "173954", 15)
event.AnchorPoint = Vector2.new(1, 0)
event.Position = UDim2.new(1, -12, 0, 10)
event.Name = "Countdown"
local eventScale = new("UIScale", event, {})
local timer = text(event, "", 0, 1, 146, 31, 16, "FFEDAC")
local timeBar = new(
	"Frame",
	event,
	{ Position = px(10, 32), Size = px(126, 4), BackgroundColor3 = hex("7DF1CF"), BorderSizePixel = 0 }
)
W.curve(timeBar, 2)
local courseHUD = frame(canvas, 0, 0, 254, 51, "214C8F")
courseHUD.AnchorPoint = Vector2.new(0.5, 1)
courseHUD.Position = UDim2.new(0.5, 0, 1, -82)
local courseText = text(courseHUD, "", 3, 1, 248, 33, 16)
local healthBar = frame(courseHUD, 8, 36, 238, 8, "FFD262", 4)
courseHUD.Visible = false

local compass = frame(canvas, 0, 0, 188, 34, "15364E", 13)
compass.AnchorPoint = Vector2.new(0.5, 0)
compass.Name = "Compass"
local compassScale = new("UIScale", compass, {})
local arrow = text(compass, "▲", 3, 1, 32, 32, 18, "81F6B2")
local marker = text(compass, "", 35, 1, 150, 32, 14)
local quest = text(hud, "", 0, 48, 194, 36, 14, "E4FEF3", true)
quest.Visible = false
local function number(n)
	if n >= 1000000 then
		return string.format("%.1fM", n / 1e6)
	end
	if n >= 10000 then
		return string.format("%.1fk", n / 1e3)
	end
	return tostring(n)
end
local function send(cmd, id)
	action:FireServer(cmd, id)
end
local dash = button(canvas, "Dash", 0, 0, 100, 41, function()
	send("Dash")
end, "FFDD7A")
dash.Visible = Input.TouchEnabled == true
dash.AnchorPoint = Vector2.new(0.5, 1)
dash.Position = UDim2.new(0.5, 0, 1, -17)
local panel = frame(canvas, 0, 0, 592, 344, "102538", 22)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Visible = false
panel.Name = "FieldKit"
local ribbon = frame(panel, 4, 4, 584, 50, "2AB9FF", 16)
local panelScale = new("UIScale", panel, {})
local keys = new("Frame", canvas, { Name = "Shortcuts", BackgroundTransparency = 1, Size = px(121, 101) })
local keysScale = new("UIScale", keys, {})
local p, carrying, charge, plot = nil, 0, 0, 0
local seals = { 0, 0, 0 }
local tracked, lap = nil, nil
local page, selected = "Journal", 1
local render, open, alert
local function shortcut(caption, destination, iconName, y, color)
	local tile = button(keys, caption, 0, y, 121, 46, function()
		open(destination)
	end, color)
	tile.Name = destination .. "Shortcut"
	tile.TextColor3 = hex("FFFFFF")
	tile.TextSize = 22
	tile.TextStrokeColor3 = hex("091B33")
	tile.TextStrokeTransparency = 0.02
	new("UIPadding", tile, { PaddingLeft = UDim.new(0, 32) })
	W.icon(tile, iconName, -25, 7, 31)
	return tile
end
local shopButton = shortcut("Shop", "Market", "Market", 0, "86EC40")
local indexButton = shortcut("Index", "Journal", "Journal", 55, "43D8FF")

local backpack = button(hud, "", 0, 0, 45, 41, function()
	inventory.filterBag("All")
	open("Bag")
end, "FFCB53")
backpack.Name = "Backpack"
W.icon(backpack, "Bag", 4, 2, 37)
local cancel = button(keys, "End run", 0, 0, 107, 38, function()
	send("EndLap")
end, "FFAB98")
cancel.Visible = false
local title = text(panel, "", 379, 9, 80, 40, 15, "FFE188")
local menuClock = frame(panel, 460, 10, 58, 38, "193F88", 11)
local menuTime = text(menuClock, "", 0, 0, 58, 38, 16, "FFF0AB")
menuTime.Name = "MenuClock"
local body = new("Frame", panel, { Size = px(560, 266), Position = px(16, 62), BackgroundTransparency = 1 })
local function clearPage()
	for _, actor in companions do
		actor.clearPreview()
	end
	body:ClearAllChildren()
end
local function close()
	if panel.Visible then
		audio.play("Close", nil, 0.82)
		prompts.Enabled = previousPrompts
	end
	panel.Visible = false
	clearPage()
	keys.Visible = true

	Gui.SelectedObject = nil
	hud.Visible = true
	event.Visible = true
	dash.Visible = Input.TouchEnabled == true
end
local cross = button(panel, "×", 526, 10, 48, 38, close, "FF5059")
cross.TextSize = 29
cross.TextColor3 = hex("FFFFFF")
local offer = {}
local tabs = {}
for i, name in { "Bag", "Journal", "Map", "Options" } do
	tabs[name] = button(panel, if name == "Journal" then "Index" else name, 14 + (i - 1) * 92, 10, 85, 39, function()
		if name == "Bag" then
			inventory.filterBag("All")
		end
		open(name)
	end)
end
local toast = frame(canvas, 0, 0, 310, 48, "24435A")
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = UDim2.new(0.5, 0, 1, -81)
toast.Visible = false
local toastScale = new("UIScale", toast, {})
local notice = text(toast, "", 10, 0, 290, 48, 15, "FFE6A5")
local icon = new("Frame", toast, { Size = px(42, 37), Position = px(8, 6), BackgroundTransparency = 1 })

local serial = 0
local center = UDim2.fromScale(0.5, 0.5)
local toastTween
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
	notice.Position = px(if id then 54 else 10, 0)
	notice.Size = px(if id then 246 else 290, 48)
	notice.Text = msg
	toast.Visible = true
	if toastTween then
		toastTween:Cancel()
		toastTween = nil
	end
	local training = (player:GetAttribute("Training") or "") ~= ""
	local destination = if panel.Visible
		then UDim2.new(0.5, 0, 0, if canvas.AbsoluteSize.Y < 460 then 41 else 52)
		else UDim2.new(0.5, 0, 1, if training then -114 else -81)
	toast.Position = destination
	if not p.reduced and not panel.Visible then
		toast.Position = destination + px(0, 12)
		toastTween = Tween:Create(toast, TweenInfo.new(0.18), { Position = destination })
		toastTween:Play()
	end
	task.delay(if id then 2.2 else 1.45, function()
		if serial == n then
			toast.Visible = false
		end
	end)
end
local function portrait(parent, id, x, y, w, pet, small, masked)
	local box = new("Frame", parent, { Size = px(w, w * 13 / 15), Position = px(x, y), BackgroundTransparency = 1 })
	local tag = draw(box, id, if pet then pet.stage else 1, pet and pet.aura, masked)
	if masked then
		return
	end
	if companions[id] and not small then
		companions[id].preview(box, tag)
	end
end
local function study()
	local sp = C.species[selected]
	local pet = p.pets[tostring(selected)]
	if not pet then
		return
	end
	local narrow = body.Size.X.Offset < 400
	local pane = frame(body, if narrow then 6 else 0, 0, 306, 266, "295587")
	local mat = new("Frame", pane, { Size = px(280, 244), Position = px(13, 11), BackgroundTransparency = 1 })
	local art = draw(mat, selected, pet.stage, pet.aura)
	local model = companions[selected].preview(mat, art, true)
	local info =
		frame(body, if narrow then 6 else 316, if narrow then 278 else 0, if narrow then 306 else 244, 266, "1B374B")
	local left = if narrow then 31 else 0
	local function caption(msg, y, h, size, tint)
		return text(info, msg, left + 6, y, 232, h, size, tint)
	end
	caption(sp[1], 3, 31, 21, "FFECBF")
	caption(C.stages[pet.stage] .. "  •  " .. C.rarity[sp[2]] .. "  •  " .. sp[3], 32, 20, 13, "8DF0BD")
	caption(C.signature(selected, pet.stage), 52, 39, 14, "F4F7FF")
	if model then
		local tracks = { "Idle", "Walk", "Run", "Sleep", "Excited", "Follow", sp[3], "Capture", "Hatch", "Evolve" }
		local i = 1
		local label = caption(if p.reduced then "Paused" else "Idle", 95, 36, 17, "FFE59F")
		if not p.reduced then
			local function choose(n)
				i = n
				model.clip = tracks[i]
				model.start = workspace:GetServerTimeNow()
				label.Text = model.clip
			end
			for _, side in { -1, 1 } do
				button(
					info,
					if side == -1 then "‹" else "›",
					left + (if side == -1 then 9 else 193),
					93,
					42,
					38,
					function()
						choose((i - 1 + side) % #tracks + 1)
					end,
					"9BDDFB"
				).TextSize =
					23
			end
			button(info, "Play " .. sp[3], left + 122, 141, 113, 39, function()
				choose(7)
			end, "A4FA36")
		else
			text(info, "Reduced motion", left + 122, 141, 113, 39, 13)
		end
		button(info, "Turn 45°", left + 9, 141, 106, 39, function()
			model.angle += math.pi / 4
			model.model.part.CFrame = CFrame.Angles(0, model.angle, 0)
		end, "9BDDFB")
		caption(if selected >= 4 then C.abilities[sp[3]] else "Select a movement", 181, 34, 13, "A8DDFF")
	else
		if selected >= 4 then
			caption(C.abilities[sp[3]], 94, 38, 13, "A8DDFF")
		end
		caption("Portrait mode  •  3D needs Mesh / Image APIs and available memory.", 131, 79, 14, "FFE6BE")
	end
	button(info, "Back to Index", left + 9, 217, 226, 40, function()
		open("Journal")
	end, "FFDD7A")
end
local function journalStamp()
	if selected == 19 or p.pets[tostring(selected)] then
		return ""
	end
	local egg = nodes["Egg" .. selected]
	return tostring(egg:GetAttribute("SizePct"))
		.. "/"
		.. tostring(egg:GetAttribute("Active"))
		.. "/"
		.. tostring(egg:GetAttribute("ReadyAt"))
		.. "/"
		.. tostring(egg:GetAttribute("Burnt"))
end
local seenStamp
local function journal()
	seenStamp = journalStamp()
	local species = C.species[selected]
	local pet = p.pets[tostring(selected)]
	local realm = C.realm(selected)
	local group = C.departments[realm]
	local name = if realm == 8 then "Fusion" else C.realms[realm].name
	local have, total = C.completion(p, realm)
	local tint = if realm == 8 then "EA94FF" else C.realms[realm].color
	local banner = frame(body, 0, 0, 294, 35, "25385B", 9)
	text(banner, name, 37, 0, 220, 35, 19, tint)
	for _, step in { -1, 1 } do
		button(banner, if step == -1 then "‹" else "›", if step == -1 then 0 else 258, 0, 36, 35, function()
			selected = C.departments[(realm - 1 + step) % 8 + 1][1]
			render()
		end, tint).TextSize =
			24
	end
	for n, id in group do
		local x, y = (n - 1) % 3 * 99, 43 + math.floor((n - 1) / 3) * 93
		local owned = p.pets[tostring(id)]
		local rarity = C.species[id][2]
		local cell = button(body, "", x, y, 94, 86, function()
			selected = id
			render()
		end, inventory.palette[rarity], id == selected)
		cell.Name = "Card" .. id
		portrait(cell, id, 15, 4, 64, owned, true, not owned)
		local caption = if owned then C.species[id][1] else "???"
		text(cell, caption, 1, 57, 92, 28, if owned then 12 else 16)
		if owned then
			text(cell, "✓", 73, 1, 18, 18, 15, "B0FF86")
		end
	end
	local rail = frame(body, 0, 230, 294, 36, "0B1731", 9)
	if have > 0 then
		frame(rail, 3, 3, 288 * have / total, 30, "72E72B", 7)
	end
	if have == total and realm ~= 8 and bit32.band(p.claimed or 0, 2 ^ (realm - 1)) == 0 then
		button(rail, "Claim crest   +" .. (60 * realm), 1, 0, 292, 36, function()
			send("Claim", realm)
		end, "A4FA36")
	else
		text(
			rail,
			if have == total then "★  Collection complete" else have .. " / " .. total .. "   rescued",
			0,
			0,
			294,
			36,
			17
		)
	end
	local info = frame(body, 304, 0, 256, 266, "1B374B")
	if body.Size.X.Offset < 400 then
		info.Position = px(0, 278)
	end
	local hero = frame(info, 8, 7, 240, 111, inventory.palette[species[2]], 11)
	portrait(hero, selected, 66, 8, 108, pet, false, not pet)
	text(hero, if realm == 8 then "Hybrid" else C.rarity[species[2]], 3, 4, 74, 20, 13)
	text(info, if pet then species[1] else "???", 4, 121, 248, 27, 21, "FFF2BF")
	if not pet then
		local egg = if selected ~= 19 then nodes["Egg" .. selected] else nil
		local description = "Combine adult DNA at Fuse"
		if egg then
			description = if egg:GetAttribute("Burnt")
				then "Nest lost • Try next round"
				elseif egg:GetAttribute("Active") == false then "Absent • "
					.. (C.chances[selected] or 100)
					.. "% per round"
				elseif (egg:GetAttribute("ReadyAt") or 0) > workspace:GetServerTimeNow() then "Nest recharging"
				elseif C.sealed(selected) then "Moon + Sun seals required"
				else (egg:GetAttribute("SizePct") or 100) .. "% size • Rescue to reveal"
		end
		text(info, description, 9, 154, 238, 44, 16, "A7DFFF")
		if not egg or egg:GetAttribute("Active") ~= false then
			button(info, "Track this species", 12, 209, 232, 44, function()
				tracked = selected
				close()
			end, "7DF736")
		end
		return
	end
	text(
		info,
		C.stages[pet.stage]
			.. "  •  "
			.. species[3]
			.. "  •  Bond "
			.. pet.bonds
			.. (if pet.blessed then "  ★" else ""),
		3,
		148,
		250,
		22,
		14,
		"A0FFD0"
	)
	button(info, if p.equip == selected then "Unequip" else "Equip", 9, 176, 101, 34, function()
		send("Equip", selected)
	end)
	if companions[selected] then
		button(info, "3D view", 116, 176, 131, 34, function()
			open("Study")
		end, "ADDAED")
	else
		text(info, C.abilities[species[3]], 112, 171, 139, 43, 12)
	end
	local cost = C.evolution[pet.stage]
	if cost then
		if (p.bag["5"] or 0) >= 2 then
			cost -= 10
		end
		button(info, "Evolve   •   " .. cost .. " nectar", 9, 219, 238, 38, function()
			send("Evolve", selected)
		end, "FFCD48")
	elseif pet.bonds >= 3 then
		button(info, if pet.aura then "Hide aura" else "Show aura", 9, 219, 238, 38, function()
			send("Aura", selected)
		end, "FF9ADA")
	else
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
		local row = frame(body, 0, (i - 1) * 70, 560, 63, "1B374B")
		local k = entry[1]
		local price = C.price[k][p[k] + 1]
		text(row, entry[2] .. "   /   " .. p[k] .. "/" .. #C.price[k], 18, 2, 325, 30, 18, "FFEDBD", true)
		text(row, entry[3], 18, 30, 320, 26, 15, nil, true)
		button(row, if price then "Buy  •  " .. price .. " nectar" else "Complete", 363, 9, 180, 44, function()
			send("Buy", k)
		end)
	end
	for i, point in { "Sell", "Fuse" } do
		button(body, "Find " .. point, (i - 1) * 286, 216, 274, 46, function()
			tracked = if point == "Sell" then "Sell" else 19
			close()
		end, if i == 1 then "FF9A8C" else "96EBFF")
	end
end
local function sell()
	text(body, "Sell supplies", 4, 0, 270, 34, 23, "FFEB9D", true)
	text(body, "One item per sale", 290, 3, 259, 29, 15, "E3F8FF")
	for j, key in C.sellable do
		local price = C.sellPrice[key]
		local count = p.bag[tostring(key)] or 0
		local row = frame(body, 0, 39 + (j - 1) * 58, 560, 51, "153F68", 11)
		W.icon(row, key, 10, 5, 39)
		text(row, C.bag[key][1], 60, 7, 164, 37, 18, nil, true)
		text(row, "×" .. count, 222, 7, 88, 37, 17, "FFE788")
		if count > 0 then
			button(row, "Sell  •  +" .. price .. " nectar", 351, 5, 202, 41, function()
				send("Sell", key)
			end, "98FF8D")
		else
			text(row, "None in bag", 351, 5, 202, 41, 15, "9DC0DF")
		end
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
	text(body, "Both parents stay with you. One hybrid per collection.", 0, 165, 560, 41, 16)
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
		local x = (i - 1) % 4 * 141 + (if i > 4 then 70 else 0)
		local y = math.floor((i - 1) / 4) * 70
		local box = frame(body, x, y, 133, 63, "1B374B", 11)
		local opened = i <= (nodes:GetAttribute("Depth") or 0)
		text(box, realm.name, 1, 1, 131, 25, 14, realm.color)
		button(box, if opened then "Track biome" else "Track gate", 5, 26, 123, 32, function()
			selected = C.departments[i][1]
			tracked = selected
			close()
		end, if opened then "95F25C" else "ABCDFE")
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
	for i, caption in { "Boxing  •  " .. p.tempo, "Speed  •  " .. p.sprint, "Trade", "Fuse" } do
		button(body, caption, (i - 1) * 142, 181, 134, 39, function()
			if i >= 3 then
				open(if i == 3 then "Trade" else "DNA Lab")
			else
				tracked = if i == 1 then "Tempo" else "Sprint"
				close()
			end
		end, if i <= 2 then "FFC962" else "C4AEFF")
	end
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
		"Dash  Shift / R2    •    Index  J / Y\nInteract  E / X    •    Bag  B    •    Close  J",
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
		text(body, "Both players keep their pets. Confirm to swap DNA.", 10, 135, 540, 58, 16)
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
	text(body, "Swap samples for +1 bond. You keep both pets. Samples expire when you leave.", 24, 51, 512, 94, 16)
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
	Manage = function()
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
		inventory.bag(body, p, send, render, portrait, function(id)
			selected = id
			open("Manage")
		end)
	end,
	Study = study,
	Trade = trade,
	Journal = journal,
	Market = market,
	Sell = sell,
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
		Gui.SelectedObject = tabs[page] or tabs.Bag
	end
	clearPage()
	title.Text = number(p.nectar) .. " N"
	ribbon.BackgroundColor3 = hex(({
		Bag = "FFAE30",
		Manage = "FFAE30",
		Map = "34D399",
		Options = "B092FF",
		Market = "91D845",
		Sell = "FF664D",
		["DNA Lab"] = "DF4EE7",
	})[page] or "2AB9FF")
	for name, b in tabs do
		b.BackgroundColor3 = hex(
			if name
					== (
						if tabs[page]
							then page
							elseif page == "Study" then "Journal"
							elseif page == "Manage" then "Bag"
							else ""
					)
				then "A1F686"
				else "91C9E9"
		)
	end
	pages[page]()
end
-- Keep the same actions within reach in portrait, with details below the list.
local stacked = false
local function layout()
	local w, h = canvas.AbsoluteSize.X, canvas.AbsoluteSize.Y
	local narrow = w < 546 and h > 500 and (page == "Bag" or page == "Manage" or page == "Journal" or page == "Study")
	local changed = narrow ~= stacked
	stacked = narrow
	local width, height = if narrow then 350 else 592, if narrow then 620 else 344
	center = UDim2.new(0.5, 0, 0.5, if h < 460 then 16 elseif narrow then 22 else 0)
	panel.Position = center
	panel.Size = px(width, height)
	ribbon.Size = px(width - 8, 50)
	panelScale.Scale = math.clamp(math.min((w - 22) / width, (h - (if narrow then 72 else 60)) / height), 0.32, 1)
	if changed then
		body.Size = if narrow then px(318, 544) else px(560, 266)
		for i, key in { "Bag", "Journal", "Map", "Options" } do
			tabs[key].Position = px(14 + (i - 1) * (if narrow then 69 else 92), 10)
			tabs[key].Size = px(if narrow then 61 else 85, 39)
		end
		cross.Position = px(if narrow then 289 else 526, 10)
		menuClock.Position = if narrow then px(281, 341) else px(460, 10)
		title.Position = if narrow then px(270, 385) else px(379, 9)
		title.TextSize = if narrow then 13 else 15
	end
	return changed
end
open = function(name)
	if not p or carrying ~= 0 or lap then
		return
	end
	if selected == 0 then
		selected = 1
	end
	page = name
	layout()
	audio.play("Open", nil, 1.3)
	if not p.reduced and not panel.Visible then
		panel.Position = center + px(0, 12)
		Tween:Create(panel, TweenInfo.new(0.16), { Position = center }):Play()
	end
	if not panel.Visible then
		toast.Visible = false
		previousPrompts = prompts.Enabled
		prompts.Enabled = false
	end
	panel.Visible = true
	hud.Visible = false
	keys.Visible = false

	event.Visible = false
	dash.Visible = false
	compass.Visible = false
	alert.Visible = false
	render()
	if Input.GamepadEnabled then
		Gui.SelectedObject = tabs[page] or tabs.Bag
	end
end
-- One compact surface, shared by opening sightings and live nest emergencies.
local alertId, otherAlert
alert = button(canvas, "", 0, 0, 292, 52, function()
	if alertId and not panel.Visible then
		tracked = alertId
	end
end, "473984")
alert.Name = "NestAlert"
alert.AnchorPoint = Vector2.new(0.5, 0)
alert.Visible = false
local alertScale = new("UIScale", alert, {})
local headline = text(alert, "", 3, 1, 286, 25, 16, "FFF59C")
local detail = text(alert, "", 3, 24, 286, 24, 14)
local secondLink = new(
	"TextButton",
	alert,
	{ Position = px(0, 26), Size = px(292, 26), BackgroundTransparency = 1, Text = "", Visible = false }
)
secondLink.Activated:Connect(function()
	if otherAlert then
		tracked = otherAlert
	end
end)
local lastMother
local seen, expires, hot, ended = nil, 0, 0, 0
local function report(t, left, pos)
	alert.Visible = false
	local token = nodes:GetAttribute("Sightings")
	local id = 0
	local best = math.huge
	for i = 1, (nodes:GetAttribute("Depth") or 0) do
		for _, n in C.departments[i] do
			local egg = nodes["Egg" .. n]
			local deadline = egg:GetAttribute("BurnAt")
			if deadline then
				local score = (egg.Position - pos).Magnitude + 2 * (deadline - t)
				if score < best then
					best = score
					id = n
				end
			end
		end
	end
	if left <= 0 then
		hot = 0
		expires = 0
		ended = 0
		return
	end
	if panel.Visible or lap or carrying ~= 0 then
		if carrying == hot and hot > 0 and id == 0 then
			audio.play("Steam", nodes["Egg" .. hot], 0.87)
			hot = 0
		end
		return
	end
	if id ~= hot then
		if id > 0 then
			local egg = nodes["Egg" .. id]
			if not egg:GetAttribute("BurnAt") then
				return
			end
			audio.play("Ignite", egg, 1.3)
		elseif hot > 0 then
			local egg = nodes["Egg" .. hot]
			local lost = egg:GetAttribute("Burnt")
			headline.Text = C.species[hot][1]
			detail.Text = if lost then "Nest lost  •  Returns next round" else "Fire out  •  Egg safe"
			alert.BackgroundColor3 = hex(if lost then "6F3349" else "096955")
			audio.play(if lost then "Crack" else "Steam", egg, 0.87)
			ended = t + 2
			if lost and tracked == hot then
				tracked = nil
			end
		end
		hot = id
	end
	alertId, otherAlert = nil, nil
	secondLink.Visible = false
	if id > 0 then
		local egg = nodes["Egg" .. id]
		local seconds = math.ceil((egg:GetAttribute("BurnAt") or t) - t)
		if seconds <= 0 then
			return
		end
		headline.TextSize = 14
		headline.Text = C.species[id][1] .. "  •  " .. C.realms[C.realm(id)].name
		local radius = C.fireRadius(p)
		local inRange = (pos - egg.Position).Magnitude <= radius
		local charged = charge <= t
		detail.Text = seconds
			.. "s  •  "
			.. (if inRange and charged then "Dash now or save for +10" else "Dash within " .. radius .. " studs")
		if inRange and charged then
			alert.BackgroundColor3 = hex("117752")
		else
			alert.BackgroundColor3 = hex("AB3528")
		end
		alertId = id
		expires = 0
	elseif t < ended then
		alert.Visible = true
		return
	elseif token then
		if seen ~= token then
			seen = token
			local lines = {}
			for n, key in C.rareIds do
				if bit32.extract(token, n - 1) == 1 and not nodes["Egg" .. key]:GetAttribute("Burnt") then
					table.insert(lines, C.sighting(key) .. "  ·  " .. C.species[key][1])
				end
			end
			if #lines > 0 then
				audio.play("Rare")
			end
			expires = t + (if #lines > 0 then 7 else 3)
			headline.TextSize = if #lines > 0 then 14 else 16
			headline.Text = lines[1] or "Biomes open"
			detail.Text = lines[2] or (if #lines > 0 then "Find it in the Index" else "No Divine or Eternal this round")
			alert.BackgroundColor3 = hex(if #lines > 0 then "5A368D" else "154577")
		end
		if t >= expires then
			return
		end
		for n, key in C.rareIds do
			if bit32.extract(token, n - 1) == 1 and not nodes["Egg" .. key]:GetAttribute("Burnt") then
				if alertId then
					otherAlert = key
					secondLink.Visible = true
				else
					alertId = key
				end
			end
		end
	else
		return
	end
	alert.Visible = true
end
local function resize()
	local w, h = canvas.AbsoluteSize.X, canvas.AbsoluteSize.Y
	local scale = math.clamp((w - 34) / 392, 0.60, 1)
	alertScale.Scale = math.clamp((w - 26) / 292, 0.69, 1)
	alert.Position = UDim2.new(0.5, 0, 0, if w >= 705 then 58 else 15 + 43 * scale)
	local railScale = math.clamp(math.min(w / 530, (h - 165) / 156), 0.70, 1)
	local top =
		math.clamp(h * 0.46 - 78 * railScale, 12 + 48 * scale, math.max(12 + 48 * scale, h - 96 - 156 * railScale))
	keys.Position = px(10, top)

	keysScale.Scale = railScale

	hudScale.Scale = scale
	eventScale.Scale = scale
	compassScale.Scale = if w < 600 then 0.78 else 1
	if layout() and panel.Visible then
		render()
	end
	toastScale.Scale = math.clamp((w - 24) / 310, 0.65, if h < 460 then 0.78 else 1)
	compass.Position = if w < 405
		then UDim2.new(0.5, 0, 0, 18 + 89 * scale)
		elseif w < 705 then UDim2.new(0.5, 0, 0, 12 + 49 * scale)
		else UDim2.new(0.5, 0, 0, 13)
	dash.Size = px(100, 41)
end
canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
-- Start the door strike locally. Server workout timestamps drive the longer loops.
local Workout = require(script.Parent:WaitForChild("Workout"))
local gestures, offsets, bindings = {}, {}, {}
RunService.PreAnimation:Connect(function()
	for joint, base in offsets do
		if joint.Parent then
			joint.Transform = base
		end
	end
	table.clear(offsets)
end)
RunService.PreSimulation:Connect(function()
	local t = workspace:GetServerTimeNow()
	for user, g in gestures do
		if
			not p
			or p.reduced
			or g.character ~= user.Character
			or (user == player and (carrying > 0 or lap))
			or not Workout.apply(g, t, offsets)
		then
			gestures[user] = nil
		end
	end
end)
local leftPunch = false
local function startGesture(user, kind, duration, source)
	if not p or not user.Character or (user == player and (lap or carrying > 0 or panel.Visible)) then
		return
	end
	local now = workspace:GetServerTimeNow()
	local previous = gestures[user]
	if previous and previous.character == user.Character and previous.kind == kind then
		local age = now - previous.at
		if source == "strike" and previous.first and age < previous.impact + 0.14 then
			previous.first = false
			return
		end
	end
	local hand = if leftPunch then -1 else 1
	if user == player and (kind == "Punch" or kind == "Tempo") then
		audio.play("Punch", nil, 0.75)
		leftPunch = not leftPunch
	end
	if p.reduced then
		return
	end
	local at = if source == "strike" then now - duration * 0.78 else now
	local g = Workout.create(user.Character, kind, at, hand, duration)
	g.first = kind == "Punch" and source == "hold"
	gestures[user] = g
end
local function windup(part, kind)
	local prompt = part:WaitForChild("Interact")
	prompt.PromptButtonHoldBegan:Connect(function(who)
		if who == player then
			startGesture(player, kind, prompt.HoldDuration, "hold")
		end
	end)
end
player:GetAttributeChangedSignal("StrikeAt"):Connect(function()
	if p then
		startGesture(player, "Punch", C.strikeDelay(p) * 0.44, "strike")
	end
end)
local function workout()
	local key = player:GetAttribute("Training")
	return if key == "Tempo" or key == "Sprint" then key else nil
end
-- Sample replicated state so a late join, streamed rig or interrupted session recovers.
local beatIndex
RunService.PreAnimation:Connect(function()
	if not p then
		return
	end
	local now = workspace:GetServerTimeNow()
	for user in bindings do
		local kind = user:GetAttribute("Training")
		local at = user:GetAttribute("WorkoutAt")
		local g = gestures[user]
		if (kind == "Tempo" or kind == "Sprint") and at and user.Character and not p.reduced then
			if not g or g.kind ~= kind or g.at ~= at or user.Character ~= g.character or not next(g.joints) then
				gestures[user] = Workout.create(user.Character, kind, at, 1, 0.26)
			end
			if user == player then
				local beat = if kind == "Tempo"
					then math.floor((now - at - 0.26) / 0.46)
					else math.floor((now - at) * 16.8 / math.pi / 2)
				if beat >= 0 and beat ~= beatIndex then
					audio.play(
						if kind == "Tempo" then "Punch" else "Tread",
						nil,
						if kind == "Tempo" then 0.9 else 1.35,
						0.17
					)
				end
				beatIndex = beat
			end
		elseif g and g.kind ~= "Punch" then
			gestures[user] = nil
			if user == player then
				beatIndex = nil
			end
		end
	end
end)
local function observe(user)
	bindings[user] = true
end
Players.PlayerAdded:Connect(observe)
Players.PlayerRemoving:Connect(function(user)
	bindings[user] = nil
	gestures[user] = nil
end)
observe(player)
for _, user in Players:GetPlayers() do
	observe(user)
end
for i = 1, 7 do
	windup(nodes["Door" .. i], "Punch")
end
local workoutCard = frame(canvas, 0, 0, 282, 81, "13273E", 14)
workoutCard.Name = "Workout"
workoutCard.AnchorPoint = Vector2.new(0.5, 1)
workoutCard.Position = UDim2.new(0.5, 0, 1, -17)
workoutCard.Visible = false
local exerciseTitle = text(workoutCard, "", 13, 4, 179, 25, 18, "FFF080", true)
local exerciseInfo = text(workoutCard, "", 13, 29, 181, 23, 14, "FFFFFF", true)
local xpTrack = frame(workoutCard, 13, 57, 171, 11, "071632", 5)
local xpFill = frame(xpTrack, 0, 0, 1, 11, "67EB56", 5)
button(workoutCard, "Stop", 195, 15, 76, 51, function()
	send("EndWorkout")
end, "FF735A")
Input.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Thumbstick1 and input.Position.Magnitude > 0.35 and workout() then
		send("EndWorkout")
	end
end)
local function toggle()
	if panel.Visible then
		close()
	else
		open("Journal")
	end
end
Input.InputBegan:Connect(function(input, consumed)
	if workout() then
		send("EndWorkout")
		return
	end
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
	if k == Enum.KeyCode.B then
		if panel.Visible and page == "Bag" then
			close()
		else
			inventory.filterBag("All")
			open("Bag")
		end
		return
	end
	if k == Enum.KeyCode.J or k == Enum.KeyCode.ButtonY then
		toggle()
	end
	if not panel.Visible and (k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.ButtonR2) then
		send("Dash")
	end
end)
for _, name in { "Market", "DNA Lab", "Journal", "Sell" } do
	nodes:WaitForChild(name):WaitForChild("Interact").Triggered:Connect(function()
		open(name)
	end)
end
nodes:WaitForChild("Guide"):WaitForChild("Interact").Triggered:Connect(function()
	if p and carrying == 0 and not lap then
		tracked = 2
		close()
		announce("Find nest 2")
	end
end)
local scenery = require(script.Parent.Scenery)
update.OnClientEvent:Connect(function(data, id, cd, slot, msg, discovery, progress, exchangeState, race, combo)
	offer = exchangeState or {}
	scenery.equip(slot)
	if slot ~= plot then
		nodes["Plot" .. slot].Sign.MaxDistance = 98
	end
	local old = p
	local finished = lap and not race
	lap = race
	cancel.Visible = lap ~= nil
	shopButton.Visible = not lap and id == 0
	indexButton.Visible = shopButton.Visible

	backpack.Visible = shopButton.Visible
	W.reduced = data.reduced
	if old then
		if id ~= 0 and carrying == 0 then
			audio.play("Rescue")
		end
		if data.strength ~= old.strength or data.sprint ~= old.sprint or data.tempo ~= old.tempo then
			audio.play(
				if data.strength ~= old.strength then "Plate" elseif data.sprint ~= old.sprint then "Tread" else "Train"
			)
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
		if data.nectar > old.nectar and not data.reduced then
			wallet.TextColor3 = hex("97FF74")
			Tween:Create(wallet, TweenInfo.new(0.6), { TextColor3 = hex("FFE184") }):Play()
		end
		if msg and msg:find("In your garden") then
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
	wallet.Text = number(p.nectar)
	income.Text = string.format("+%.2f/s", C.income(p) / 10)
	muscle.Text = tostring(p.strength)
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
		title.Text = number(p.nectar) .. " N"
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

local elapsed, motionTime = 0, 0
RunService.Heartbeat:Connect(function(dt)
	motionTime += dt
	if p and motionTime >= 1 / 30 then
		motionTime %= 1 / 30
		local ch = player.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if root then
			scenery.motion(workspace:GetServerTimeNow(), root.Position, p.reduced)
		end
	end
	elapsed += dt
	if elapsed < 0.08 or not p then
		return
	end
	elapsed = 0
	local t = workspace:GetServerTimeNow()
	if panel.Visible and page == "Journal" and seenStamp ~= journalStamp() then
		render()
	end
	if panel.Visible and page == "Sell" then
		local ch = player.Character
		local pivot = ch and ch:FindFirstChild("HumanoidRootPart")
		if not pivot or (pivot.Position - nodes.Sell.Position).Magnitude > 10 then
			close()
		end
	end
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
			else "173954"
	)
	menuTime.Text = string.format("%d:%02d", math.floor(countdown / 60), countdown % 60)
	menuClock.BackgroundColor3 = event.BackgroundColor3
	timeBar.Size =
		px(126 * math.clamp(if left <= 0 then -left / (C.round.fall + C.round.rise) else left / C.round.open, 0, 1), 4)
	timeBar.BackgroundColor3 = hex(if left <= 0 then "76F5FF" elseif left <= C.round.warn then "FFE878" else "9AFF72")
	local variant = C.events[nodes:GetAttribute("Weather") or 1]
	local total = nodes:GetAttribute("Contributions") or 0
	local pollen = if total >= C.goal then "Titan calmed" else "Titan " .. total .. "/" .. C.goal
	local board = nodes.Board.Sign
	local opened = nodes:GetAttribute("Depth") or 0
	local special = {}
	if nodes.Egg29:GetAttribute("Active") then
		table.insert(special, C.sighting(29))
	end
	if nodes.Egg28:GetAttribute("Active") then
		table.insert(special, C.sighting(28))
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
		elseif opened == 7 then "ALL BIOMES OPEN"
		else "NEXT   /   " .. string.upper(C.realms[opened + 1].name)
	board.Discovery.Text = if left <= 0
		then "Your collection is safe"
		elseif #special > 0 then table.concat(special, "   •   ")
		elseif active then pollen .. "   /   " .. seconds .. "s"
		else "Train at your plot   •   Break the gate"
	for i = 1, 7 do
		board["Lab" .. i].BackgroundTransparency = if left > 0 and i <= opened then 0 else 0.78
	end
	dash.Text = if t < charge
		then string.format("Ready in %.1f", charge - t)
		elseif Input.TouchEnabled then "Dash"
		elseif Input.GamepadEnabled then "Dash   R2"
		else "Dash   Shift"
	dash.BackgroundColor3 = hex(if t < charge then "93B3BD" else "FFDD7A")
	dash.Visible = not panel.Visible and (Input.TouchEnabled or carrying > 0 or lap ~= nil or t < charge)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not workspace.CurrentCamera then
		return
	end
	audio.tick(p, t, root.Position, left, phase)
	collapse(t, root.Position, p, left, phase)
	local kind = workout()
	workoutCard.Visible = kind ~= nil
	if kind then
		if panel.Visible then
			close()
		end
		alert.Visible = false
		compass.Visible = false
		courseHUD.Visible = false
		dash.Visible = false
		local k = string.lower(kind)
		local rank = p[k] or 0
		local fraction = (p[k .. "XP"] or 0) / C.cost(rank)
		exerciseTitle.Text = (if kind == "Tempo" then "Boxing" else "Running") .. "  •  Lv " .. rank
		exerciseInfo.Text = (
			if kind == "Tempo"
				then string.format("%.1f hits/s", 1 / C.strikeDelay(p))
				else string.format("%.1f studs/s", C.speed(p))
		)
			.. "   "
			.. math.floor(fraction * 100)
			.. "%"
		xpFill.Size = px(math.max(1, fraction * 171), 11)
		scenery.update(t, root.Position, p.reduced, nil, p.trail or 0, nil)
		return
	end
	report(t, left, root.Position)
	if canvas.AbsoluteSize.X < 705 then
		compass.Position = UDim2.new(
			0.5,
			0,
			0,
			if alert.Visible
				then alert.Position.Y.Offset + 58
				else (if canvas.AbsoluteSize.X < 405 then 18 + 89 * hudScale.Scale else 12 + 49 * hudScale.Scale)
		)
	end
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
		courseHUD.BackgroundColor3 = hex("214C8F")
		healthBar.BackgroundColor3 = hex("FFD262")
		local hp = gate:GetAttribute("Health") or C.durability[depth + 1]
		courseText.Text = C.realms[depth + 1].name .. "  •  " .. hp .. " HP"
		healthBar.Size = px(238 * hp / C.durability[depth + 1], 8)
	end
	local zone = math.floor((-root.Position.Z - C.gate(1)) / 112) + 1
	if zone ~= lastMother then
		lastMother = nil
	end
	if
		zone >= 1
		and zone <= depth
		and left > 0
		and not closeGate
		and not lap
		and not panel.Visible
		and not toast.Visible
	then
		local door = nodes["Door" .. zone]
		local temp = door:GetAttribute("Temperature") or 24
		local expiry = door:GetAttribute("MotherUntil")
		local alive = door:GetAttribute("MotherAlive") ~= false
		if not alive and lastMother == zone then
			audio.play("Crack", nil, 0.86)
			announce("Mother lost  •  Faster fire spread")
		end
		lastMother = if alive then zone else nil
		local seconds = if expiry then math.max(0, math.ceil(expiry - t)) else 0
		courseHUD.Visible = true
		courseText.Text = temp .. "°C  •  " .. (if alive then "Mother " .. seconds .. "s  +25%" else "Mother lost")
		courseHUD.BackgroundColor3 = hex(if temp >= 85 then "962E39" elseif temp >= 60 then "AB5027" else "214C8F")
		healthBar.Size = px(238 * math.min(1, temp / 100), 8)
		healthBar.BackgroundColor3 = hex(if temp >= 85 then "FF5039" elseif temp >= 60 then "FFAD43" else "95F36D")
	end
	local activeLight = if lap
		then lap.nextPoint
		elseif carrying ~= 0 then nil
		elseif tracked == "Den" then 4
		elseif not tracked and p.equip == 2 and (p.trail or 0) < 3 then (p.trail or 0) + 1
		else nil
	scenery.update(t, root.Position, p.reduced, activeLight, p.trail or 0, lap)
	local target, name
	local destination = 0
	local waiting
	local pos = root.Position
	local remaining
	if not lap and carrying == 0 then
		quest.Text = if tracked == 0
			then "Follow the compass to your plot"
			elseif tracked == 19 then "Follow the compass to Fuse"
			elseif type(tracked) == "number" then "Tracking  •  " .. C.species[tracked][1]
			else C.quest(p)
	end
	if left <= 0 then
		target = nodes.Heart.Position
		name = "Sanctuary"
		quest.Text = if phase == "Collapse" then "Safety recall • collection secure" else "Rebuilding the biomes"
	elseif lap or (carrying == 0 and tracked == "Den") then
		destination = 1
		local step = if lap then lap.nextPoint else 4
		target = if step == 4 then nodes.Burrow.Position else nodes["Ember" .. step].Position
		name = C.course[step]
		if lap then
			local elapsedRace = t - lap.start
			wallet.Text = if elapsedRace < 0
				then "Start in " .. math.ceil(-elapsedRace)
				else string.format("%.1fs", elapsedRace)
			muscle.Text = (step - 1) .. "/3"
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
				quest.Text = "Fire  " .. distance .. " st"
				quest.TextColor3 = hex(if distance < 12 then "FF9985" else "FFF2C1")
				break
			end
		end
	elseif tracked == "Sprint" or tracked == "Tempo" then
		target = nodes[tracked .. plot].Position
		name = if tracked == "Sprint" then "Run speed" else "Boxing"
		if (target - pos).Magnitude < 7 then
			tracked = nil
		end
	elseif tracked == "Sell" then
		target = nodes.Sell.Position
		name = "Sell"
		if (target - pos).Magnitude <= 7 then
			tracked = nil
		end
	elseif tracked == 0 then
		target = nodes["Plot" .. plot].Position
		name = "My plot"
	elseif tracked == 19 then
		target = nodes["DNA Lab"].Position
		name = "Fuse"
		if (target - pos).Magnitude <= 7 then
			tracked = nil
		end
	else
		if type(tracked) == "number" and tracked > 0 and nodes["Egg" .. tracked]:GetAttribute("Active") == false then
			tracked = nil
		end
		local onTrail = not tracked and p.equip == 2 and (p.trail or 0) < 3
		local id = if onTrail then 2 else tracked or (if selected == 19 then 1 else selected)
		if
			not tracked
			and not onTrail
			and (p.pets[tostring(id)] or nodes["Egg" .. id]:GetAttribute("Active") == false)
		then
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
			if egg:GetAttribute("Burnt") then
				name = "Burnt nest"
			elseif egg:GetAttribute("Active") == false then
				quest.Text = "This species is absent this round"
				name = "Rare chamber"
			elseif not waiting and egg:GetAttribute("SizePct") then
				name ..= "  " .. egg:GetAttribute("SizePct") .. "%"
			end
		end
	end
	quest.Visible = lap ~= nil or carrying > 0
	local final = target
	target, name = Route.waypoint(pos, destination, target, name, carrying > 0, depth)
	if left > 0 and depth < destination and carrying == 0 then
		quest.Text = if closeGate
			then "Strike together • " .. (2 + p.strength) .. " damage per hit"
			elseif depth == 0 then "Train at your plot"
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
		and left > 0
		and not closeGate
		and (tracked ~= nil or carrying > 0 or waiting ~= nil or lap ~= nil or depth > 0 or activeLight ~= nil)
		and (carrying > 0 or waiting ~= nil or delta.Magnitude > (if lap or tracked == "Den" then 4 else 9))
end)
