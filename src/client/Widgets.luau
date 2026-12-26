local W = {}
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
function W.frame(parent, x, y, w, h, color, r)
	local o = W.new(
		"Frame",
		parent,
		{ Position = px(x, y), Size = px(w, h), BackgroundColor3 = hex(color or "122A3B"), BorderSizePixel = 0 }
	)
	W.curve(o, r or 14)
	return o
end
function W.text(parent, msg, x, y, w, h, size, color, left)
	return W.new("TextLabel", parent, {
		BackgroundTransparency = 1,
		Position = px(x, y),
		Size = px(w, h),
		Font = Enum.Font.GothamBold,
		TextColor3 = hex(color or "FFF6DE"),
		Text = msg,
		TextSize = size,
		TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
		TextWrapped = true,
	})
end
function W.button(parent, msg, x, y, w, h, callback, color)
	local o = W.new("TextButton", parent, {
		Position = px(x, y),
		Size = px(w, h),
		Font = Enum.Font.GothamBold,
		BackgroundColor3 = hex(color or "80EDAF"),
		TextColor3 = hex("102838"),
		Text = msg,
		TextSize = 15,
		TextWrapped = true,
		AutoButtonColor = true,
		Selectable = true,
	})
	W.curve(o, 11)
	o.Activated:Connect(callback)
	return o
end
return W
