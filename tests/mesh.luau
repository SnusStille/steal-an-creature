local r = require("@lune/roblox")
local fs = require("@lune/fs")
local place = r.deserializePlace(fs.readFile("SaveAnEgg.rbxl"))
local Mesh = require("@lune/luau").load(place.StarterPlayer.StarterPlayerScripts.Bloom.Skin.Source, {
	environment = { Vector3 = r.Vector3, Color3 = r.Color3, CFrame = r.CFrame, Instance = r.Instance, Enum = r.Enum },
})()
for _, name in { "Bushfox", "Sporeling", "Golem", "Griffin", "Antler", "Stalker" } do
	local folder = place.ReplicatedStorage[name]
	local proxy = {
		GetAttribute = function(_, k)
			return folder:GetAttribute(k)
		end,
		WaitForChild = function(_, key)
			return assert(folder:FindFirstChild(key))
		end,
	}
	local data = Mesh.unpack(proxy)
	assert(data == fs.readFile("assets/" .. name:lower() .. "/" .. name .. ".bfx"))
	local asset = Mesh.decode(data)
	local m = { vertices = 0, faces = 0, bones = 0, normals = 0 }
	function m:AddBone(opts)
		assert(not opts.ParentId or opts.ParentId <= self.bones)
		self.bones += 1
		return self.bones
	end
	function m:AddVertex(p)
		assert(p.Magnitude < 5)
		self.vertices += 1
		return self.vertices
	end
	function m:AddColor(c, a)
		return self.vertices
	end
	function m:SetVertexBones(_, ids)
		assert(ids[1] and #ids <= 2)
	end
	function m:SetVertexBoneWeights(_, weights)
		assert(math.abs(weights[1] + (weights[2] or 0) - 1) < 1e-5)
	end
	function m:AddTriangle(a, b, c)
		assert(a and b and c and a ~= b and b ~= c and a ~= c)
		self.faces += 1
		return self.faces
	end
	function m:SetFaceColors(_, a)
		assert(#a == 3)
	end
	function m:AddNormal()
		self.normals += 1
		return self.normals
	end
	function m:SetFaceNormals(_, a)
		assert(#a == 3)
	end
	function m:RemoveUnused() end
	Mesh.build(asset, m, function() end)
	assert(
		m.vertices > 4000 and m.bones == (if name == "Griffin" then 29 else 25) and m.faces > 7000 and m.faces < 10000
	)
	asset.template = r.Instance.new("MeshPart")
	local actor = Mesh.create(asset, 0.8)
	local count = 0
	for key, clip in asset.clips do
		count += 1
		for t = 0, #clip - 1 do
			Mesh.animate(actor, key, t / 15, 1)
			for _, b in actor.bones do
				assert(b.Transform.Position.Magnitude < 2)
			end
		end
	end
	assert(count == 10)
	local abilities = {
		Bushfox = "Fleet",
		Golem = "Bloom",
		Sporeling = "Shell",
		Griffin = "Gust",
		Antler = "Bloom",
		Stalker = "Shell",
	}
	for _, key in { "Idle", "Walk", "Run", "Sleep", "Excited", "Follow", "Capture", "Hatch", "Evolve", abilities[name] } do
		assert(asset.clips[key], name .. " missing " .. key)
	end
	print(
		"Embedded " .. name .. ":",
		#data,
		"bytes,",
		m.vertices,
		"vertices,",
		m.faces,
		"triangles,",
		m.bones,
		"bones,",
		count,
		"tracks sampled"
	)
end
