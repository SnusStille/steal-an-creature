local G = require("../src/shared/Glyphs")
local C = require("../src/shared/Catalog")
local output = {}
for id = 1, 22 do
	local rows = G.rows(id)
	assert(#rows == 13)
	local drawn = table.create(13)
	for i = 1, 13 do
		drawn[i] = table.create(15, ".")
	end
	for _, s in G.spans(id) do
		for y = s[2] + 1, s[2] + s[4] do
			for x = s[1] + 1, s[1] + s[3] do
				drawn[y][x] = s[5]
			end
		end
	end
	for y = 1, 13 do
		assert(rows[y] == table.concat(drawn[y]))
	end
	table.insert(output, { C.species[id] or { "Watch", "", "", "FD6573", "FFA946", "FFF7BA" }, rows })
end
require("@lune/fs").writeFile("build/art.json", require("@lune/serde").encode("json", output))
print("22 portraits, reconstructed from in-game rectangles")
