-- Offline layout proof. Uses the property values produced by the real client
-- in the Lune fixture. Type rendering, gradients and lighting are approximate.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local function color(c)
	return string.format("#%02x%02x%02x", math.round(255 * c.R), math.round(255 * c.G), math.round(255 * c.B))
end
local function child(o, kind)
	for _, v in o.children do
		if v.kind == kind then
			return v
		end
	end
end
local function esc(s)
	return s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end
return function(canvas, title)
	local width, height = canvas.AbsoluteSize.X, canvas.AbsoluteSize.Y
	local out = {}
	local function emit(fmt, ...)
		table.insert(out, string.format(fmt, ...))
	end
	emit(
		'<svg width="%d" height="%d" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">',
		width,
		height
	)
	emit(
		'<image xlink:href="../docs/%s.png" width="%d" height="%d" preserveAspectRatio="xMidYMid slice"/>',
		if title == "Training" then "Gym" else "Market",
		width,
		height
	)
	local function draw(o, pw, ph)
		if o.Visible == false or not o.Size then
			return
		end
		local pos = o.Position or r.UDim2.fromOffset(0, 0)
		local anchor = o.AnchorPoint or r.Vector2.zero
		local scale = (child(o, "UIScale") or {}).Scale or 1
		local w, h = pw * o.Size.X.Scale + o.Size.X.Offset, ph * o.Size.Y.Scale + o.Size.Y.Offset
		if w <= 0 or h <= 0 then
			return
		end
		local x = pw * pos.X.Scale + pos.X.Offset - w * anchor.X * scale
		local y = ph * pos.Y.Scale + pos.Y.Offset - h * anchor.Y * scale
		emit('<g transform="translate(%g,%g) scale(%g) rotate(%g %g %g)">', x, y, scale, o.Rotation or 0, w / 2, h / 2)
		if o.kind == "ImageLabel" and o.Name:match("^Art%d") then
			local dark = o.ImageColor3.R == 0
			local path = if dark
				then "portrait-mask-" .. o.Name:sub(4) .. ".png"
				else "../assets/portraits/" .. o.Name:sub(4) .. ".png"
			emit('<image xlink:href="%s" width="%g" height="%g"/>', path, w, h)
		end
		local radius, edge, pad = child(o, "UICorner"), child(o, "UIStroke"), child(o, "UIPadding")
		if o.BackgroundColor3 and o.BackgroundTransparency ~= 1 then
			local fill = color(o.BackgroundColor3)
			if child(o, "UIGradient") then
				local id = "shade" .. #out
				emit(
					'<linearGradient id="%s" x1="0" x2="0" y1="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>',
					id,
					fill,
					color(o.BackgroundColor3 * r.Color3.fromHex("BEDDFF"))
				)
				fill = "url(#" .. id .. ")"
			end
			emit(
				'<rect width="%g" height="%g" rx="%g" fill="%s" fill-opacity="%g" stroke="%s" stroke-width="%g"/>',
				w,
				h,
				if radius then radius.CornerRadius.Offset else 0,
				fill,
				1 - (o.BackgroundTransparency or 0),
				if edge then color(edge.Color) else "none",
				if edge then edge.Thickness else 0
			)
		end
		local left = if pad and pad.PaddingLeft then pad.PaddingLeft.Offset else 0
		local bottom = if pad and pad.PaddingBottom then pad.PaddingBottom.Offset else 0
		emit('<g transform="translate(%g 0)">', left)
		if o.Text and o.Text ~= "" then
			local start = o.TextXAlignment == r.Enum.TextXAlignment.Left
			local y = if o.TextYAlignment == r.Enum.TextYAlignment.Bottom
				then h - bottom - 3
				else h * 0.5 + o.TextSize * 0.34
			emit(
				'<text x="%g" y="%g" font-family="DejaVu Sans" font-weight="bold" font-size="%g" text-anchor="%s" fill="%s" stroke="%s" stroke-width="%g" paint-order="stroke fill" stroke-linejoin="round">%s</text>',
				if start then 0 else (w - left) * 0.5,
				y,
				math.min(o.TextSize, (w - left) / (utf8.len(o.Text) * 0.64)),
				if start then "start" else "middle",
				color(o.TextColor3),
				if o.TextStrokeColor3 then color(o.TextStrokeColor3) else "none",
				if o.TextStrokeTransparency == 0.02 then 4 else 0.8,
				esc(o.Text)
			)
		end
		for _, v in o.children do
			draw(v, w - left, h - bottom)
		end
		emit("</g></g>")
	end
	draw(canvas, width, height)
	emit("</svg>")
	fs.writeFile("build/" .. title .. ".svg", table.concat(out, "\n"))
end
