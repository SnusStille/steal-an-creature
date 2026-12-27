local RS = game:GetService("ReplicatedStorage")
local C = require(RS.Bloom.Catalog)
local glyphs = require(RS.Bloom.Glyphs)
local cache = {}
local hex = Color3.fromHex

-- Share one immutable 336 x 192 image. Small clients can always draw
-- the original field glyphs when EditableImage allocation is unavailable.
local atlas
local function getAtlas()
	local image = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(336, 192) })
	if not image then
		return false
	end
	local decode = require(script.Parent.Skin).unpack
	local bytes = buffer.fromstring(decode(RS:WaitForChild("ForestCards")))
	image:WritePixelsBuffer(Vector2.zero, image.Size, bytes)
	return Content.fromObject(image)
end
local function template(id, masked)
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
	group.Name = if masked then "Silhouette" else "Portrait"
	group.BackgroundTransparency = 1
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromScale(1, 1)
	if id <= 6 then
		if atlas == nil then
			local ok, data = pcall(getAtlas)
			atlas = if ok then data else false
		end
		if atlas then
			local sprite = Instance.new("ImageLabel")
			sprite.Name = "Art" .. id
			sprite.Size = UDim2.fromScale(1, 1)
			sprite.BackgroundTransparency = 1
			sprite.ImageContent = atlas
			sprite.ImageRectOffset = Vector2.new((id - 1) % 3 * 112, math.floor((id - 1) / 3) * 96)
			sprite.ImageRectSize = Vector2.new(112, 96)
			sprite.ImageColor3 = if masked then Color3.new() else Color3.new(1, 1, 1)
			sprite.Parent = group
			return group
		end
	end
	for _, s in glyphs.spans(id) do
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		local paint = palette[s[5]]
		if masked then
			paint = hex("101935")
		elseif s[5] ~= "@" and s[5] ~= "#" then
			local light = (s[2] + s[4] * 0.5) * 0.8 + s[1] * 0.19
			paint = if light < 5
				then paint:Lerp(hex("FFF6C5"), 0.21)
				else paint:Lerp(hex("331843"), math.min(0.27, (light - 5) * 0.043))
		end
		bar.BackgroundColor3 = paint
		bar.Size = UDim2.fromScale(s[3] / 15, s[4] / 13)
		bar.Position = UDim2.fromScale(s[1] / 15, s[2] / 13)
		bar.Parent = group
	end
	return group
end
return function(parent, id, stage, aura, masked)
	local key = if masked then -id else id
	if not cache[key] then
		cache[key] = template(id, masked)
	end
	local pic = cache[key]:Clone()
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
