-- Windborne sentinel. Flight feathers are grouped around two shoulder pivots.
local r = require("@lune/roblox")
local V, at, rot = r.Vector3.new, r.CFrame.new, r.CFrame.Angles
return function(nodes, index, perch, tint, obj, part, oval)
	local model = obj(nodes, "Model", "Mother" .. index)
	local gold, dark, ivory, jade = "F6A335", "102439", "FFF0CE", "136F71"
	local function plume(parent, frame, size, color, glow)
		return oval(parent, "Plume", size, perch * frame, color, if glow then "Neon" else "SmoothPlastic")
	end
	local socket = part(model, "Aura", V(0.1, 0.1, 0.1), perch * at(0, 2, 7), ivory)
	socket.Transparency = 1
	local light = obj(socket, "PointLight", "Gleam")
	light.Color = r.Color3.fromHex("FFECCF")
	light.Range = 17
	light.Brightness = 2.8
	plume(model, rot(-0.39, 0, 0), V(4.8, 5.5, 4.95), jade)
	plume(model, at(0, 0.15, 1.18), V(4.18, 5, 3.34), ivory)
	for j = -2, 2 do
		plume(
			model,
			at(j * 1.04, -2.4, -2.72) * rot(0.81, j * -0.2, 0.24 * j),
			V(1.34, 7 - math.abs(j) * 0.97, 1.19),
			if j % 2 == 0 then tint else jade
		)
	end
	plume(model, at(0, 2.18, 1.02), V(5.1, 4.46, 4.2), ivory)
	for _, d in { -1, 1 } do
		local wing = obj(model, "Model", if d == 1 then "Right" else "Left")
		plume(wing, at(3.43 * d, 0.74, -0.45) * rot(0, 0, 0.62 * d), V(6, 2.88, 2.26), jade)
		for j = 0, 6 do
			local length = 7.6 - 0.58 * j
			local shaft = at(d * (4.42 - j * 0.33), 1.69 - j * 0.3, -0.84) * rot(-0.15, 0, d * (0.98 - 0.238 * j))
			plume(
				wing,
				shaft * at(0.35 * d * length, 0, 0),
				V(length, 1.31, 1.18),
				if j % 2 == 0 then jade else "1F9691"
			)
			plume(wing, shaft * at(0.73 * d * length, 0, 0), V(length * 0.37, 0.83, 0.94), tint, j % 2 == 0)
			plume(
				wing,
				shaft * at(0.12 * d * length, 0, 0.64),
				V(length * 0.51, 1.1, 1.02),
				if j % 2 == 0 then tint else "57C8AA"
			)
		end
		for j = 0, 2 do
			plume(
				model,
				at(d * (1.46 + j * 0.29), 1.32 - j * 0.64, 1.7 - j * 0.25) * rot(0, 0, d * (0.57 + j * 0.22)),
				V(1.2, 3.38, 0.98),
				if j == 2 then tint else ivory
			)
		end
		plume(model, at(d * 1.41, 3.78, 0.44) * rot(-0.62, 0, -0.58 * d), V(1.42, 4.5, 1.38), jade)
		plume(model, at(d * 1.58, 4.14, 0.91) * rot(-0.62, 0, -0.61 * d), V(0.85, 3.47, 0.84), tint)
		local eye = at(d * 1.08, 2.36, 2.87) * rot(0, d * 0.28, d * 0.26)
		plume(model, eye, V(1.69, 1.53, 0.61), dark)
		plume(model, eye * at(0, 0, 0.16), V(1.22, 1.23, 0.54), tint, true)
		plume(model, eye * at(-d * 0.13, 0.09, 0.34), V(0.7, 0.98, 0.31), dark)
		plume(model, eye * at(-0.21, 0.33, 0.495), V(0.27, 0.29, 0.15), "FFFFFF", true)
		plume(model, eye * at(0, 0.77, 0.1), V(2.16, 0.54, 0.73), jade)
		plume(model, at(d * 0.86, -2.32, 1.15), V(0.94, 1.06, 1.38), gold)
	end
	plume(model, at(0, 1.8, 3.07) * rot(-0.4, 0, 0), V(1.57, 1.18, 2.02), gold)
	part(model, "Beak", V(0.94, 0.94, 0.87), perch * at(0, 1.48, 3.61) * rot(0.27, 0, math.pi / 4), gold)
	for j = 0, 1 do
		local size = 1.69 - 0.61 * j
		part(
			model,
			"Diadem",
			V(size, size, 0.52),
			perch * at(0, 3.89, 2.74 + 0.11 * j) * rot(-0.28, 0, math.pi / 4),
			if j == 0 then gold else tint,
			if j == 0 then "Metal" else "Neon"
		)
	end
end
