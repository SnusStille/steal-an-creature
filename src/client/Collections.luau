local W = require(script.Parent.Widgets)
local C = require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local frame, button, text, new = W.frame, W.button, W.text, W.new
local px = UDim2.fromOffset
local I = {}
local palette = { "3277B0", "2B956D", "3259CF", "903EC6", "BD731A", "C33B6F", "713786", "0B939A" }
local order, filter, query, slot, bagFilter, bagOrder = 1, 1, "", 1, 1, false
local offset = 0
local function scroll(parent)
	return new(
		"ScrollingFrame",
		parent,
		{
			Position = px(0, 46),
			Size = px(310, 220),
			BackgroundTransparency = 1,
			CanvasSize = px(0, 0),
			BorderSizePixel = 0,
			ScrollBarThickness = 5,
			ScrollBarImageColor3 = Color3.fromHex("8DF9FF"),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}
	)
end
function I.pets(body, p, selected, selectPet, portrait, send, refresh, study)
	local sorts = { "Name", "Rarity", "Income", "Bond" }
	local filters = { "All", "Stars", "Locked", "Shown" }
	local search = new(
		"TextBox",
		body,
		{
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
		}
	)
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
	local details = frame(body, 318, 0, 242, 266, "16569B")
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
			text(
				details,
				"Rescue an egg to fill your collection. Try clearing filters or searching by name.",
				18,
				35,
				206,
				172,
				18
			)
			return
		end
		for n, id in ids do
			local item = pet(id)
			local sp = C.species[id]
			local card = button(list, "", 4 + (n - 1) % 3 * 99, 4 + math.floor((n - 1) / 3) * 110, 92, 102, function()
				offset = list.CanvasPosition.Y
				selectPet(id)
			end, palette[sp[2]])
			if id == selected then
				new(
					"UIStroke",
					card,
					{ Color = Color3.fromHex("FFF373"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
				)
			end
			portrait(card, id, 21, 9, 50, item, true)
			text(card, sp[1], 1, 51, 90, 30, 12)
			text(
				card,
				string.format("+%.1f/s", C.speciesIncome(id, item) * (1 + p.Habitat) / 10),
				1,
				81,
				90,
				18,
				12,
				"FFEB7E"
			)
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
		portrait(details, selected, 7, 39, 106, a)
		text(
			details,
			C.rarity[sp[2]]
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
		text(details, C.abilities[sp[3]], 3, 123, 236, 23, 13)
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
		button(details, if selected <= 2 then "3D study" else "Details & evolution", 8, 227, 226, 32, function()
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
function I.bag(body, p, send, refresh)
	local filterNames = { "All", "Eggs", "Equipment", "Resources", "Consumables", "Evolution", "Special" }
	button(body, filterNames[bagFilter], 0, 0, 163, 38, function()
		bagFilter = bagFilter % 7 + 1
		refresh()
	end, "93E7FF")
	button(body, if bagOrder then "Quantity" else "Name", 172, 0, 133, 38, function()
		bagOrder = not bagOrder
		refresh()
	end, "FFDC68")
	local list = scroll(body)
	local ids = {}
	local function count(i)
		return p.bag[tostring(i)] or 0
	end
	for i, entry in C.bag do
		if bagFilter == 1 or filterNames[bagFilter] == entry[2] then
			table.insert(ids, i)
		end
	end
	table.sort(ids, function(a, b)
		if bagOrder and count(a) ~= count(b) then
			return count(a) > count(b)
		end
		return C.bag[a][1] < C.bag[b][1]
	end)
	if not table.find(ids, slot) then
		slot = ids[1]
	end
	for j, id in ids do
		local item = C.bag[id]
		local card = button(list, "", 4 + (j - 1) % 3 * 99, 5 + math.floor((j - 1) / 3) * 108, 91, 99, function()
			slot = id
			refresh()
		end, palette[item[4]])
		W.icon(card, id, 24, 8, 42)
		text(card, item[1], 2, 49, 87, 31, 12)
		text(card, "×" .. count(id), 2, 77, 87, 20, 14, "FFF08A")
	end
	local box = frame(body, 318, 0, 242, 266, "175698")
	local item = C.bag[slot]
	W.icon(box, slot, 86, 10, 70)
	text(box, item[1] .. " ×" .. count(slot), 4, 80, 234, 30, 19)
	text(box, C.rarity[item[4]] .. "  •  " .. item[2], 4, 108, 234, 23, 14, "FFD872")
	text(box, item[3], 12, 132, 218, 78, 15)
	if slot == 2 or slot == 5 then
		text(box, "Applies automatically", 6, 216, 230, 38, 16, "9BFFD6")
	elseif count(slot) == 0 then
		text(box, "Not collected yet", 6, 216, 230, 38, 16)
	else
		button(box, if slot == 3 then "Craft band" else "Use item", 10, 214, 222, 42, function()
			send("Use", slot)
		end)
	end
end
return I
