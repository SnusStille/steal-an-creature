local RS = game:GetService("ReplicatedStorage")
local C = require(RS.Bloom.Catalog)
local glyphs = require(RS.Bloom.Glyphs)
local cache = {}
local hex = Color3.fromHex

local function template(id)
	local species = C.species[id] or { "", "", "", "FD6573", "FFA946", "FFF7BA" }
	local coat = hex(species[4])
	local palette = {
		a = coat,
		s = coat:Lerp(Color3.new(), 0.36),
		t = hex(species[5]),
		c = hex(species[6]),
		["#"] = hex("111329"),
		["@"] = hex("FFFFFF"),
	}
	local group = Instance.new("Frame")
	group.Name = "Portrait"
	group.BackgroundTransparency = 1
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromScale(1, 1)
	for _, s in glyphs.spans(id) do
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = palette[s[5]]
		bar.Size = UDim2.fromScale(s[3] / 15, s[4] / 13)
		bar.Position = UDim2.fromScale(s[1] / 15, s[2] / 13)
		bar.Parent = group
	end
	return group
end
return function(parent, id, stage, aura)
	if not cache[id] then
		cache[id] = template(id)
	end
	local pic = cache[id]:Clone()
	pic.Parent = parent
	if aura or stage == 3 then
		local halo = Instance.new("UIStroke")
		halo.Color = hex(if aura then "FF9ED7" else "FFDF76")
		halo.Thickness = 2
		halo.Parent = pic
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.25, 0)
		corner.Parent = pic
	end
	return pic
end
