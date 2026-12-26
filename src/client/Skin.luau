-- BFX2 is an embedded, data-only skin generated from the Blender armature.
-- One EditableMesh feeds every local instance, each with its own pose.
local Mesh = {}
function Mesh.unpack(folder)
	local chunks = {}
	for i = 1, folder:GetAttribute("Chunks") do
		local text = folder:WaitForChild("Stream" .. i).Value
		chunks[i] = (text:gsub("%x%x", function(pair)
			return string.char(tonumber(pair, 16))
		end))
	end
	return table.concat(chunks)
end

function Mesh.decode(raw)
	local data = buffer.fromstring(raw)
	assert(raw:sub(1, 4) == "BFX2", "Unknown Bushfox asset")
	local i = 4
	local function byte()
		local x = buffer.readu8(data, i)
		i += 1
		return x
	end
	local function index()
		local x = buffer.readu16(data, i)
		i += 2
		return x
	end
	local function short()
		local x = buffer.readi16(data, i)
		i += 2
		return x
	end
	local function position()
		local x, y, z = short(), short(), short()
		return Vector3.new(x, y, z) / 4096
	end
	local function name()
		local n = byte()
		i += n
		return buffer.readstring(data, i - n, n)
	end
	local nv, nt, nb, na = index(), index(), byte(), byte()
	local asset = { center = position(), bones = {}, vertices = {}, faces = {}, clips = {} }
	for j = 1, nb do
		local key, parent = name(), byte()
		assert(parent < j)
		asset.bones[j] = { name = key, parent = parent, point = position() }
	end
	for j = 1, nv do
		local point = position()
		local red, green, blue = byte(), byte(), byte()
		local a, b, w = byte(), byte(), byte()
		assert(a > 0 and a <= nb and b <= nb and (b > 0 or w == 255))
		asset.vertices[j] = { point, Color3.fromRGB(red, green, blue), a, b, w / 255 }
	end
	for j = 1, nt do
		local a, b, c, smooth = index(), index(), index(), byte()
		assert(asset.vertices[a] and asset.vertices[b] and asset.vertices[c])
		local p = asset.vertices[a][1]
		-- A collapsed sliver can disappear after 1/4096 quantization.
		if (asset.vertices[b][1] - p):Cross(asset.vertices[c][1] - p).Magnitude > 1e-8 then
			table.insert(asset.faces, { a, b, c, smooth == 1 })
		end
	end
	for _ = 1, na do
		local key, n = name(), byte()
		local clip = { duration = (n - 1) / 15 }
		for f = 1, n do
			local pose = {}
			for j = 1, nb do
				local v = position()
				local x, y, z, w = short() / 32767, short() / 32767, short() / 32767, short() / 32767
				pose[j] = CFrame.new(v.X, v.Y, v.Z, x, y, z, w)
			end
			clip[f] = pose
		end
		asset.clips[key] = clip
	end
	assert(i == #raw and asset.clips.Idle)
	return asset
end

function Mesh.build(asset, m, pause)
	local joints, points, tints, smooth = {}, {}, {}, {}
	for i, bone in asset.bones do
		joints[i] = m:AddBone({
			Name = bone.name,
			ParentId = joints[bone.parent],
			CFrame = CFrame.new(bone.point),
			Virtual = false,
		})
	end
	for i, v in asset.vertices do
		local id = m:AddVertex(v[1])
		points[i] = id
		tints[i] = m:AddColor(v[2], 1)
		if v[4] == 0 or v[5] == 1 then
			m:SetVertexBones(id, { joints[v[3]] })
			m:SetVertexBoneWeights(id, { 1 })
		else
			m:SetVertexBones(id, { joints[v[3]], joints[v[4]] })
			m:SetVertexBoneWeights(id, { v[5], 1 - v[5] })
		end
		if i % 500 == 0 then
			pause()
		end
	end
	for i, f in asset.faces do
		local a, b, c = f[1], f[2], f[3]
		local tri = m:AddTriangle(points[a], points[b], points[c])
		m:SetFaceColors(tri, { tints[a], tints[b], tints[c] })
		if f[4] then
			for k = 1, 3 do
				local idx = f[k]
				if not smooth[idx] then
					smooth[idx] = m:AddNormal()
				end
			end
			m:SetFaceNormals(tri, { smooth[a], smooth[b], smooth[c] })
		else
			local normal = m:AddNormal()
			m:SetFaceNormals(tri, { normal, normal, normal })
		end
		if i % 600 == 0 then
			pause()
		end
	end
	m:RemoveUnused()
end
function Mesh.load(folder)
	local asset = Mesh.decode(Mesh.unpack(folder))
	local service = game:GetService("AssetService")
	local editable = assert(service:CreateEditableMesh(), "Mesh memory budget exhausted")
	local ok, result = pcall(function()
		Mesh.build(asset, editable, task.wait)
		return service:CreateMeshPartAsync(Content.fromObject(editable), {
			CollisionFidelity = Enum.CollisionFidelity.Box,
		})
	end)
	if not ok then
		editable:Destroy()
		error(result)
	end
	asset.template = result
	asset.source = editable
	asset.vertices = nil
	asset.faces = nil
	return asset
end

function Mesh.create(asset, scale)
	local part = asset.template:Clone()
	part.Name = asset.label or "Companion"
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Anchored = true
	part.Color = Color3.new(1, 1, 1)
	part.Material = Enum.Material.SmoothPlastic
	part.Size *= scale
	local bones = {}
	for i, b in asset.bones do
		local bone = part:FindFirstChild(b.name, true) or Instance.new("Bone")
		local parent = asset.bones[b.parent]
		bone.Name = b.name
		bone.CFrame = CFrame.new((b.point - (if parent then parent.point else Vector3.zero)) * scale)
		bone.Parent = bones[b.parent] or part
		bones[i] = bone
	end
	return { part = part, bones = bones, offset = CFrame.new(asset.center * scale), clips = asset.clips, scale = scale }
end
function Mesh.animate(actor, key, seconds, blend)
	local clip = actor.clips[key]
	local tick = (seconds % clip.duration) * 15
	local idx = math.min(math.floor(tick) + 1, #clip - 1)
	for j, bone in actor.bones do
		local delta = clip[idx][j]:Lerp(clip[idx + 1][j], tick - (idx - 1))
		local target = delta.Rotation + delta.Position * actor.scale
		bone.Transform = if blend < 1 then bone.Transform:Lerp(target, blend) else target
	end
end
return Mesh
