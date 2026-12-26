-- Convert only the position and index streams of this audited glTF. Two
-- right wedges per triangle keep the landmark editable without asset IDs.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V, F = r.Vector3.new, r.CFrame
return function(part, parent, z)
	local data = buffer.fromstring(fs.readFile("assets/quaternius/Petal_1.bin"))
	assert(buffer.len(data) == 528)
	local function vertex(i)
		local k = buffer.readu16(data, 448 + i * 2) * 12
		assert(k < 168)
		return V(buffer.readf32(data, k), buffer.readf32(data, k + 4), buffer.readf32(data, k + 8))
	end
	local function triangle(a, b, c, color)
		local ab, ac, bc = b - a, c - a, c - b
		if ab.Magnitude > ac.Magnitude and ab.Magnitude > bc.Magnitude then
			a, c = c, a
		elseif ac.Magnitude > bc.Magnitude then
			a, b = b, a
		end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local back = bc.Unit
		local up = bc:Cross(right).Unit
		local h = math.abs(ab:Dot(up))
		local function wedge(mid, x, z, w)
			if w > 0.01 then
				part(
					parent,
					"Petal",
					V(0.08, h, w),
					F.fromMatrix(mid, x, up, z),
					color,
					"SmoothPlastic",
					false,
					"WedgePart"
				)
			end
		end
		wedge((a + b) / 2, right, back, math.abs(ab:Dot(back)))
		wedge((a + c) / 2, -right, -back, math.abs(ac:Dot(back)))
	end
	for i = 0, 4 do
		local m = F.new(0, 4, z or 0) * F.Angles(0, i * math.pi * 0.4, 0) * F.new(0, 0, -5) * F.Angles(-0.45, 0, 0)
		for t = 0, 36, 3 do
			triangle(
				m * (vertex(t) * 23),
				m * (vertex(t + 1) * 23),
				m * (vertex(t + 2) * 23),
				({ "FFB348", "FFCD61", "FFE488" })[t % 9 / 3 + 1]
			)
		end
	end
end
