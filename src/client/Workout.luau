-- Joint names vary between R6, legacy R15 and upgraded avatar rigs.
-- Never write to rig attachments or C0. Transform is layered after the Animator.
local W = {}
local endpoints = {
	UpperTorso = "Waist",
	Torso = "RootJoint",
	LowerTorso = "Root",
	Head = "Neck",
}
local targets = { Waist = { "Core", 0 }, RootJoint = { "Base", 0 }, Root = { "Base", 0 }, Neck = { "Neck", 0 } }
for _, d in { "Left", "Right" } do
	for part, role in
		{ UpperArm = "Shoulder", Arm = "Shoulder", LowerArm = "Elbow", UpperLeg = "Hip", Leg = "Hip", LowerLeg = "Knee", Foot = "Ankle" }
	do
		endpoints[d .. part] = d .. role
		targets[d .. role] = { role, if d == "Left" then -1 else 1 }
	end
end
function W.bind(character)
	local found = {}
	for _, obj in character:GetDescendants() do
		local upgraded = obj:IsA("AnimationConstraint")
		if not upgraded and not obj:IsA("Motor6D") then
			continue
		end
		local joint = obj.Name:gsub(" ", "")
		if not targets[joint] then
			local distal = if upgraded then obj.Attachment1 and obj.Attachment1.Parent else obj.Part1
			joint = distal and endpoints[distal.Name:gsub(" ", "")]
		end
		local target = targets[joint]
		if target and (not found[joint] or upgraded) then
			local basis = if upgraded and obj.Attachment0 then obj.Attachment0.CFrame else obj.C0
			found[joint] = { motor = obj, axes = basis.Rotation, key = target[1], side = target[2] }
		end
	end
	if found.RootJoint and not found.Waist then
		found.RootJoint.key = "Core"
	end
	return found
end
local function ease(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function pose(kind, joint, side, hand, u, age)
	if kind == "Tempo" and age >= 0.46 then
		hand = -hand
		u = (age - 0.46) / 0.29
	end
	local push = ease((u - 0.39) / 0.61)
	local load = math.sin(math.pi * math.min(1, u)) ^ 2
	local follow = math.sin(math.pi * math.clamp((u - 1) / 0.42, 0, 1))
	if kind == "Sprint" then
		local phase = age * 16.8
		local stride = math.sin(phase) * side
		if joint == "Shoulder" then
			return -0.87 * stride + 0.08, 0, 0.14 * side
		elseif joint == "Elbow" then
			return 1.24 + 0.25 * stride, 0, 0
		elseif joint == "Hip" then
			return 0.84 * stride + 0.23, 0, 0
		elseif joint == "Knee" then
			return -0.32 - 0.98 * math.max(0, side * math.cos(phase)), 0, 0
		elseif joint == "Core" then
			return -0.24, 0.18 * math.sin(phase), 0.06 * math.cos(phase)
		elseif joint == "Neck" then
			return 0.18, -0.13 * math.sin(phase), 0
		end
	elseif kind == "Train" then
		local lift = ease((u - 0.26) / 0.74) * (1 - ease((u - 1.24) / 0.78))
		local dip = math.sin(math.pi * math.min(1, u * 1.14)) ^ 2
		if joint == "Shoulder" then
			return 0.89 + 1.93 * lift + 0.06 * follow, 0, side * (0.35 - 0.13 * lift)
		elseif joint == "Elbow" then
			return 1.54 * (1 - lift) + 0.11, 0, 0
		elseif joint == "Hip" then
			return 0.65 * dip, 0, 0.085 * side
		elseif joint == "Knee" then
			return -0.94 * dip, 0, 0
		elseif joint == "Core" then
			return -0.26 * dip + 0.10 * lift, 0, 0
		elseif joint == "Neck" then
			return 0.13 * dip + 0.07 * lift, 0, 0
		end
	else
		local swing = 0.53 * push - 0.43 * load - 0.09 * follow
		if joint == "Shoulder" then
			if side == hand then
				return 0.48 + 1.15 * push - 0.57 * load - 0.14 * follow, 0.22 * side * push, -0.11 * side
			else
				return 0.69 - 0.16 * push, 0, -0.17 * side
			end
		elseif joint == "Elbow" then
			return if side == hand then 1.29 - 1.21 * push + 0.34 * follow else 1.54, 0, 0
		elseif joint == "Hip" then
			return 0.13 * load - 0.16 * side * hand * push, -0.17 * swing * hand, 0
		elseif joint == "Knee" then
			return -0.28 * load, 0, 0
		elseif joint == "Core" then
			return -0.15 * push, swing * hand, 0.07 * side * load
		elseif joint == "Neck" then
			return 0.08 * push, -0.74 * swing * hand, 0
		end
	end
	return 0, 0, 0
end

local impact = { Train = 0.60, Sprint = 0.88, Tempo = 0.30 }
local length = { Train = 1.38, Sprint = 1.98, Tempo = 1.12 }
function W.create(character, kind, at, hand, punchDuration)
	local joints = W.bind(character)
	local scale = impact[kind] or math.max(0.08, punchDuration)
	return {
		at = at,
		character = character,
		kind = kind,
		hand = hand,
		impact = scale,
		duration = length[kind] or scale * 2.25,
		joints = joints,
	}
end
function W.apply(g, now, offsets)
	local age = math.max(now - g.at, 0)
	if age >= g.duration then
		return false
	end
	local u = age / g.impact
	local kind = g.kind
	local weight = ease(age / math.min(g.impact * 0.34, 0.13)) * ease(
		(g.duration - age) / math.min(g.impact * 1.1, 0.29)
	)
	for _, v in g.joints do
		local joint = v.motor
		if not joint.Parent then
			continue
		end
		if kind == "Punch" and (v.key == "Shoulder" or v.key == "Elbow") and v.side ~= g.hand then
			continue
		end
		local base = joint.Transform
		offsets[joint] = base
		local axes = v.axes
		local side = if v.side == 0 then g.hand else v.side
		local x, y, z = pose(kind, v.key, side, g.hand, u, age)
		local dy = 0
		if v.key == "Base" or (v.key == "Core" and not g.joints.Waist) then
			if kind == "Train" then
				dy = -0.38 * math.sin(math.pi * math.min(1, u * 1.14)) ^ 2
			elseif kind == "Sprint" then
				dy = 0.17 * math.sin(age * 16.8) ^ 2
			elseif kind == "Tempo" then
				dy = -0.10 + 0.08 * math.cos(age * 13.65)
			end
		elseif v.key == "Ankle" and kind == "Sprint" then
			x = -0.32 * side * math.cos(age * 16.8)
		end
		local aim = axes:Inverse() * CFrame.new(0, dy, 0) * CFrame.Angles(x, y, z) * axes
		joint.Transform = base:Lerp(aim, weight)
	end
	return true
end
return W
