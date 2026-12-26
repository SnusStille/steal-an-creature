local W = { reduced = false }
local Tween = game:GetService("TweenService")
local audio = require(script.Parent.AudioMix)
local hex = Color3.fromHex
local px = UDim2.fromOffset
function W.new(kind, parent, props)
	local o = Instance.new(kind)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
function W.curve(o, r)
	W.new("UICorner", o, { CornerRadius = UDim.new(0, r) })
end
local function skin(o, r, kind)
	W.curve(o, r)
	local stroke = W.new("UIStroke", o, {
		Color = hex("092047"),
		Thickness = if kind == "panel" then 3 else 1.8,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	W.new("UIGradient", o, {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), hex(if kind == "panel" then "8BADF1" else "BEDDFF")),
	})
	if kind == "key" then
		local shine = W.new("Frame", o, {
			BackgroundColor3 = hex("FFFFFF"),
			BackgroundTransparency = 0.62,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -16, 0, 2),
			Position = px(8, 3),
		})
		W.curve(shine, 2)
	end
	return stroke
end
function W.frame(parent, x, y, w, h, color, r)
	local fill = ({ ["102538"] = "1C5C92", ["1B374B"] = "153F68", ["24435A"] = "235492", ["172E40"] = "1E5090" })[color or ""]
		or color
		or "175EAC"
	local o = W.new(
		"Frame",
		parent,
		{ Position = px(x, y), Size = px(w, h), BackgroundColor3 = hex(fill), BorderSizePixel = 0 }
	)
	skin(o, r or 14, if r == 22 then "panel" else "frame")
	return o
end
function W.text(parent, msg, x, y, w, h, size, color, left)
	return W.new("TextLabel", parent, {
		BackgroundTransparency = 1,
		Position = px(x, y),
		Size = px(w, h),
		Font = if size >= 15 then Enum.Font.FredokaOne else Enum.Font.GothamBold,
		TextColor3 = hex(color or "FFFFFF"),
		TextStrokeColor3 = hex("092348"),
		TextStrokeTransparency = if size >= 17 then 0.4 else 0.7,
		Text = msg,
		TextSize = size,
		TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
		TextWrapped = true,
	})
end
function W.button(parent, msg, x, y, w, h, callback, color, selected)
	local o = W.new("TextButton", parent, {
		Position = px(x, y),
		Size = px(w, h),
		Font = Enum.Font.FredokaOne,
		BackgroundColor3 = hex(color or "6AF354"),
		TextColor3 = hex("0B2250"),
		Text = msg,
		TextSize = if w < 75 then 14 else 16,
		TextWrapped = true,
		AutoButtonColor = false,
		Selectable = true,
	})
	local outline = skin(o, math.min(11, h / 3), if msg == "" then "frame" else "key")
	if selected then
		outline.Color = hex("FFF373")
		outline.Thickness = 3
	end
	local normal = outline.Color
	local base = nil
	o.MouseEnter:Connect(function()
		outline.Color = hex("FFE980")
	end)
	o.MouseLeave:Connect(function()
		outline.Color = normal
		if base then
			o.Position = base
			base = nil
		end
	end)
	o.MouseButton1Down:Connect(function()
		if not W.reduced then
			base = o.Position
			o.Position = base + px(0, 2)
		end
	end)
	o.MouseButton1Up:Connect(function()
		if base then
			o.Position = base
			base = nil
		end
	end)
	o.Activated:Connect(function()
		audio.play("Tap", nil, 1.35)
		callback()
	end)
	return o
end
-- Compact two-tone illustrations drawn entirely with native GUI objects.
function W.icon(parent, key, x, y, size)
	local box = W.new("Frame", parent, { Size = px(size, size), Position = px(x, y), BackgroundTransparency = 1 })
	local function tile(cx, cy, w, h, c, angle, r)
		local q = W.new("Frame", box, {
			Position = UDim2.fromScale(cx / 32, cy / 32),
			Size = UDim2.fromScale(w / 32, h / 32),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = angle or 0,
			BackgroundColor3 = hex(c),
			BorderSizePixel = 0,
		})
		W.curve(q, r or 3)
		return q
	end
	local ink, gold, light = "13245D", "FFAF1C", "FFF195"
	if key == "Menu" then
		for k = 0, 3 do
			tile(9 + 14 * (k % 2), 9 + 14 * math.floor(k / 2), 11, 11, ink, 0, 3)
		end
	elseif key == 1 then
		tile(16, 16, 23, 29, ink, 0, 18)
		tile(16, 16, 19, 25, "FF7045", 0, 16)
		tile(12, 10, 6, 6, light)
		tile(19, 20, 8, 7, gold)
	elseif key == 2 then
		for _, s in { -1, 1 } do
			tile(16 + 9 * s, 16, 9, 21, ink)
			tile(16 + 9 * s, 16, 6, 16, "ADCFFF")
		end
		tile(16, 16, 22, 6, ink)
		tile(16, 15, 20, 3, "C2FAFF")
	elseif key == 3 then
		tile(16, 16, 22, 22, ink, 45)
		tile(16, 16, 18, 18, gold, 45)
		tile(12, 12, 8, 8, light, 45)
	elseif key == 4 then
		tile(16, 19, 25, 23, ink, 0, 14)
		tile(16, 19, 21, 19, "D055E8", 0, 13)
		tile(20, 6, 14, 7, "5EFF71", -30)
		tile(11, 14, 6, 5, "FFA0EC")
	elseif key == 5 then
		for i = 0, 3 do
			tile(16, 16, 6, 30, "9AFFF6", i * 45)
		end
		tile(16, 16, 11, 11, "FFFFFF", 45)
	elseif key == 6 then
		tile(16, 16, 26, 22, ink, -12)
		tile(16, 16, 22, 18, "68EDEB", -12)
		tile(16, 13, 22, 5, ink, -12)
		tile(12, 20, 8, 5, gold, -12)
	elseif key == "Journal" then
		tile(16, 16, 27, 24, ink, -8)
		tile(17, 15, 22, 18, "FFF6CA", -8)
		tile(16, 15, 3, 20, "E6A34F", -8)
		tile(21, 8, 4, 10, "F95455", -8)
	elseif key == "Market" then
		tile(16, 19, 24, 21, ink)
		tile(16, 19, 20, 16, "F8E498")
		tile(17, 23, 8, 11, "AD6748")
		for k = 1, 5 do
			tile(6 + (k - 1) * 5, 10, 6, 12, if k % 2 == 0 then "FFF7EA" else "FE5B43", 0, 2)
		end
	elseif key == "Options" then
		for k = 0, 3 do
			tile(16, 16, 7, 30, ink, k * 45)
		end
		tile(16, 16, 23, 23, ink, 0, 14)
		tile(16, 16, 18, 18, "E9F5FF", 0, 12)
		tile(16, 16, 9, 9, ink, 0, 6)
	elseif key == "Boots" then
		tile(12, 13, 16, 23, ink, 8)
		tile(16, 23, 27, 11, ink)
		tile(12, 13, 11, 18, "C36036", 8)
		tile(16, 22, 22, 6, "FEA736")
		tile(12, 7, 13, 5, light, 8)
		tile(14, 15, 7, 2, light, 8)
	elseif key == "Lantern" then
		tile(16, 7, 12, 12, ink, 0, 9)
		tile(16, 7, 7, 7, gold, 0, 6)
		tile(16, 19, 21, 24, ink)
		tile(16, 19, 16, 16, "48FFBD")
		tile(16, 19, 8, 8, "F4FFF1", 45)
		for _, h in { 9, 28 } do
			tile(16, h, 24, 4, gold)
		end
	elseif key == "Habitat" then
		tile(16, 20, 25, 20, ink)
		tile(16, 21, 20, 13, "FFDF9F")
		tile(16, 23, 8, 11, "A45324")
		for _, side in { -1, 1 } do
			tile(16 + 6 * side, 10, 20, 9, ink, 35 * side)
			tile(16 + 6 * side, 10, 18, 5, "7CED57", 35 * side)
		end
	elseif key == "Bag" then
		tile(16, 6, 14, 11, ink, 0, 6)
		tile(16, 7, 8, 8, "FFCB53")
		tile(16, 22, 31, 12, ink, 0, 5)
		tile(16, 18, 26, 26, ink, 0, 8)
		tile(16, 18, 21, 21, "C85027", 0, 6)
		tile(16, 14, 21, 13, "FF8939", 0, 5)
		tile(16, 22, 18, 12, ink, 0, 4)
		tile(16, 22, 14, 8, gold)
		tile(16, 16, 6, 6, ink, 45, 2)
		tile(16, 16, 3, 3, light, 45, 1)
		tile(12, 10, 8, 2, "FFE5A0", -8)
	elseif key == "Pets" then
		light = "214282"
		for i = 1, 4 do
			tile(i * 7 - 1, if i == 2 or i == 3 then 7 else 12, 6, 9, light, (i - 2.5) * 12, 6)
		end
		tile(16, 21, 17, 14, light, 0, 11)
	else
		tile(16, 16, 28, 28, ink, 0, 20)
		tile(16, 16, 23, 23, gold, 0, 18)
		tile(16, 16, 13, 13, light, 45)
	end
end
return W
