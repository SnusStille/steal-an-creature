local W = require(script.Parent.Widgets)
local C = require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local frame, button, text, new = W.frame, W.button, W.text, W.new
local px = UDim2.fromOffset
local I = {}
local palette = { "6488A8", "17CB7A", "277AF4", "B44AF9", "FFA224", "F24087", "7836C5", "00C8CD" }
local order, filter, query = 1, 1, ""
I.palette = palette
local offset = 0
local function scroll(parent)
	return new("ScrollingFrame", parent, {
		Position = px(0, 46),
		Size = px(310, 220),
		BackgroundTransparency = 1,
		CanvasSize = px(0, 0),
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Color3.fromHex("8DF9FF"),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
end
function I.pets(body, p, selected, selectPet, portrait, send, refresh, study)
	local sorts = { "Name", "Rarity", "Income", "Bond" }
	local filters = { "All", "Stars", "Locked", "At home" }
	local search = new("TextBox", body, {
		Position = px(0, 0),
		Size = px(136, 38),
		Text = query,
		PlaceholderText = "Find a pet",
		ClearTextOnFocus = false,
		Font = Enum.Font.FredokaOne,
		TextSize = 15,
		TextColor3 = Color3.fromHex("132859"),
		BackgroundColor3 = Color3.fromHex("F0FCFF"),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	W.curve(search, 10)
	button(body, sorts[order], 144, 0, 78, 38, function()
		order = order % 4 + 1
		offset = 0
		refresh()
	end, "FFE780")
	button(body, filters[filter], 230, 0, 76, 38, function()
		filter = filter % 4 + 1
		offset = 0
		refresh()
	end, "8FF5FF")
	local list = scroll(body)
	local details = frame(body, 318, 0, 242, 266, "22395C")
	if body.Size.X.Offset < 400 then
		details.Position = px(6, 278)
	end
	local function show()
		list:ClearAllChildren()
		details:ClearAllChildren()
		local ids = {}
		local function placed(id)
			for _, v in p.slots do
				if id == v then
					return true
				end
			end
			return false
		end
		local function pet(id)
			return p.pets[tostring(id)]
		end
		for i, v in C.species do
			local a = pet(i)
			if
				a
				and string.find(v[1]:lower(), query:lower(), 1, true)
				and (
					filter == 1
					or (filter == 2 and a.favorite)
					or (filter == 3 and a.locked)
					or (filter == 4 and placed(i))
				)
			then
				table.insert(ids, i)
			end
		end
		local function score(id)
			if order == 2 then
				return C.species[id][2]
			elseif order == 3 then
				return C.speciesIncome(id, pet(id))
			elseif order == 4 then
				return pet(id).bonds
			end
			return 0
		end
		table.sort(ids, function(a, b)
			if score(a) == score(b) then
				return C.species[a][1] < C.species[b][1]
			end
			return score(a) > score(b)
		end)
		list.CanvasSize = px(0, math.ceil(#ids / 3) * 110 + 5)
		if not table.find(ids, selected) then
			selected = ids[1]
		end
		if not selected then
			text(list, "No matches", 0, 45, 300, 48, 20)
			text(details, "Save an egg or clear your filters.", 18, 35, 206, 172, 18)
			return
		end
		for n, id in ids do
			local item = pet(id)
			local sp = C.species[id]
			local card = button(list, "", 4 + (n - 1) % 3 * 99, 4 + math.floor((n - 1) / 3) * 110, 92, 102, function()
				offset = list.CanvasPosition.Y
				selectPet(id)
			end, palette[sp[2]], id == selected)
			portrait(card, id, 16, 5, 60, item, true)
			text(card, sp[1], 1, 66, 90, 33, 13)
			if item.favorite then
				text(card, "★", 0, 3, 20, 20, 16, "FFDE45")
			end
			if item.locked then
				text(card, "L", 70, 3, 20, 20, 13)
			end
		end
		list.CanvasPosition = Vector2.new(0, offset)
		local a = pet(selected)
		local sp = C.species[selected]
		text(details, sp[1], 2, 5, 238, 25, 20)
		portrait(details, selected, 10, 29, 95, a)
		text(
			details,
			(if selected == 19 then "Hybrid" else C.rarity[sp[2]])
				.. "\n"
				.. C.mutations[a.variant or 1]
				.. "  "
				.. (a.size or 100)
				.. "%\n"
				.. C.stages[a.stage]
				.. "  •  "
				.. a.bonds
				.. " bonds",
			107,
			32,
			132,
			89,
			14,
			"FFEA93"
		)
		text(
			details,
			string.format("+%.2f / 10s   •   %s", C.speciesIncome(selected, a) * (1 + p.Habitat), sp[3]),
			3,
			121,
			236,
			24,
			15,
			"A4FFBB"
		)
		local function toggle(cmd)
			send(cmd, selected)
		end
		button(details, if a.favorite then "Unstar" else "Favorite", 8, 151, 108, 31, function()
			toggle("Favorite")
		end, "FFDD5D")
		button(details, if a.locked then "Unlock" else "Lock", 124, 151, 110, 31, function()
			toggle("Lock")
		end, "9ADEFF")
		button(details, if placed(selected) then "Remove" else "Place", 8, 189, 108, 31, function()
			toggle("Place")
		end)
		button(details, if p.equip == selected then "Unequip" else "Equip", 124, 189, 110, 31, function()
			toggle("Equip")
		end)
		button(details, if selected <= 3 then "3D study" else "Details & evolution", 8, 227, 226, 32, function()
			study(selected)
		end, "A9F6FF")
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		query = search.Text
		offset = 0
		show()
	end)
	show()
end
local bagTab, chosen, scrollY = "All", nil, 0
function I.filterBag(tab)
	bagTab, chosen, scrollY = tab, nil, 0
end
function I.bag(body, p, send, refresh, portrait, manage)
	local rows = {}
	local current
	local function add(tab, row)
		if bagTab ~= "All" and bagTab ~= tab then
			return
		end
		table.insert(rows, row)
		if row.key == chosen then
			current = row
		end
	end
	-- Sorted by catalogue order. Pet keys and item keys live in separate namespaces.
	for id, sp in C.species do
		local pet = p.pets[tostring(id)]
		if pet then
			add("Pals", { key = "p" .. id, id = id, name = sp[1], rarity = sp[2], pet = pet })
		end
	end
	for id, data in C.bag do
		local count = p.bag[tostring(id)] or 0
		if count > 0 then
			add(
				if id == 1 then "Eggs" elseif id == 2 then "Gear" else "Loot",
				{ key = "i" .. id, id = id, name = data[1], rarity = data[4], count = count }
			)
		end
	end
	for _, key in { "Boots", "Habitat", "Lantern" } do
		if p[key] > 0 then
			add("Gear", {
				key = key,
				id = key,
				name = if key == "Boots" then "Trail boots" elseif key == "Lantern" then "Mint lantern" else key,
				count = p[key],
				upgrade = true,
				rarity = 3,
			})
		end
	end
	current = current or rows[1]
	chosen = current and current.key
	for n, tab in { "All", "Pals", "Eggs", "Gear", "Loot" } do
		button(body, tab, 1 + 62 * (n - 1), 0, 55, 36, function()
			I.filterBag(tab)
			refresh()
		end, if bagTab == tab then "ACF949" else "82DDFF", bagTab == tab)
	end
	local list = scroll(body)
	local box = frame(body, 318, 0, 242, 266, "22395C")
	if body.Size.X.Offset < 400 then
		box.Position = px(6, 278)
	end
	if not current then
		local tips = {
			All = "Rescue an egg to start collecting.",
			Pals = "Carry an egg back to your plot.",
			Eggs = "Rescue two in a row to earn an Ember egg.",
			Gear = "Craft a band from three amber in Loot.",
			Loot = "Each rescue earns amber.",
		}
		W.icon(list, "Bag", 110, 33, 81)
		text(list, "Nothing here yet", 4, 125, 296, 32, 20)
		text(box, tips[bagTab], 18, 35, 206, 176, 18, "FFFAB5")
		return
	end
	local height = math.ceil(#rows / 3) * 108 + 5
	list.CanvasSize = px(0, height)
	for n, row in rows do
		local card = button(list, "", 4 + (n - 1) % 3 * 99, 4 + math.floor((n - 1) / 3) * 108, 91, 99, function()
			chosen = row.key
			scrollY = list.CanvasPosition.Y
			refresh()
		end, palette[row.rarity], row == current)
		if row.pet then
			portrait(card, row.id, 12, 6, 67, row.pet, true)
			if row.id == p.equip then
				text(card, "★", 0, 2, 20, 20, 18, "FFEE75")
			end
		else
			W.icon(card, row.id, 19, 7, 53)
			local chip = frame(card, 54, 4, 34, 21, "122D47", 7)
			text(chip, if row.count > 99 then "99+" else "×" .. row.count, 0, 0, 34, 21, 13, "FFF08A")
		end
		text(card, row.name, 1, 62, 89, 33, 13)
	end
	list.CanvasPosition = Vector2.new(0, math.min(scrollY, math.max(0, height - 220)))
	local id, pet = current.id, current.pet
	local tier = if pet and id == 19 then "Hybrid" else C.rarity[current.rarity]
	if pet then
		local placed = false
		for _, v in p.slots do
			if id == v then
				placed = true
			end
		end
		portrait(box, id, 65, 6, 112, pet)
		if pet.blessed then
			text(box, "+25%", 3, 6, 56, 22, 15, "FCDB60")
		end
		text(box, current.name, 3, 106, 236, 25, 20)
		text(
			box,
			tier .. "  •  " .. C.stages[pet.stage] .. "  •  " .. (pet.size or 100) .. "%",
			2,
			133,
			238,
			23,
			14,
			"FFDD7A"
		)
		text(
			box,
			string.format(
				"%s  +%.2f / 10s",
				if placed then "Earning" else "Potential",
				C.speciesIncome(id, pet) * (1 + p.Habitat)
			),
			3,
			161,
			236,
			29,
			18,
			"94FFBE"
		)
		button(box, if placed then "Recall" else "Place", 9, 215, 107, 41, function()
			send("Place", id)
		end)
		button(box, "Manage", 125, 215, 108, 41, function()
			filter, query, offset = 1, "", 0
			manage(id)
		end, "83E2FF")
		return
	end
	if current.upgrade then
		local descriptions = {
			Boots = "+" .. p.Boots .. " running speed",
			Habitat = (1 + p.Habitat) .. "× base income  •  " .. math.min(3, 1 + p.Habitat) .. " garden spots",
			Lantern = "Your gate lantern glows mint green.",
		}
		W.icon(box, id, 83, 14, 76)
		text(box, current.name, 3, 95, 236, 30, 20)
		text(box, "Rank " .. current.count .. " / " .. #C.price[id], 2, 127, 238, 23, 15, "FFDD7A")
		text(box, descriptions[id], 6, 155, 230, 46, 16)
		local price = C.price[id][current.count + 1]
		if price then
			button(box, "Upgrade  •  " .. price .. " nectar", 10, 214, 222, 42, function()
				send("Buy", id)
			end)
		else
			text(box, "Fully upgraded", 6, 216, 230, 38, 16, "9BFFD6")
		end
		return
	end
	local item = C.bag[id]
	W.icon(box, id, 86, 10, 70)
	text(box, item[1] .. " ×" .. current.count, 4, 80, 234, 30, 19)
	text(box, tier .. "  •  " .. item[2], 4, 108, 234, 23, 14, "FFD872")
	text(box, item[3], 12, 132, 218, 78, 15)
	if id == 2 or id == 5 then
		text(box, "Applies automatically", 6, 216, 230, 38, 16, "9BFFD6")
	else
		button(box, if id == 3 then "Craft band" else "Use item", 10, 214, 222, 42, function()
			send("Use", id)
		end)
	end
end
return I
