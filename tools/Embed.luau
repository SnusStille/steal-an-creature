-- Keep binary transport out of executable source. Chunks fit StringValue limits.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
return function(game)
	local data = fs.readFile("assets/bushfox/Bushfox.bfx")
	assert(data:sub(1, 4) == "BFX2")
	local folder = r.Instance.new("Folder")
	folder.Name = "Bushfox"
	local step = 32000
	folder:SetAttribute("Chunks", math.ceil(#data / step))
	for offset = 1, #data, step do
		local value = r.Instance.new("StringValue")
		value.Name = "Stream" .. ((offset - 1) / step + 1)
		value.Value = string.gsub(data:sub(offset, offset + step - 1), ".", function(x)
			return string.format("%02x", string.byte(x))
		end)
		value.Parent = folder
	end
	folder.Parent = game.ReplicatedStorage
end
