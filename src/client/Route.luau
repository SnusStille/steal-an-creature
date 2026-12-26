-- Each island has one continuous walkable link to the sanctuary.
-- Stay on that link until the next turn is safely on land.
local C = require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local Route = {}
local flat = Vector3.new(1, 0, 1)
local lanes = {}
for i, realm in C.realms do
	local axis = CFrame.Angles(0, math.rad(realm.angle), 0).LookVector
	lanes[i] = { axis = axis, gate = axis * 48, landing = axis * 101 }
end

function Route.waypoint(position, destination, target, label, carrying)
	local pos = position * flat
	local lane, along, side = 0, -math.huge, 0
	for i, path in lanes do
		local d = pos:Dot(path.axis)
		if d > along then
			lane, along = i, d
			side = (pos - path.axis * d).Magnitude
		end
	end
	-- An inbound runner must line up with the end of the rail before turning.
	local current = lanes[lane]
	if pos.Magnitude > 54 and lane ~= destination then
		if along > 98 and side > 7 then
			return current.landing, "Bridge"
		end
		if carrying then
			return target, label
		end
		return current.axis * 44, "Sanctuary"
	end
	if destination ~= 0 and not (lane == destination and along >= 98) then
		local dest = lanes[destination]
		local ahead = pos:Dot(dest.axis)
		if (pos - dest.axis * ahead).Magnitude > 7 or ahead < 0 then
			return dest.gate, C.realms[destination].name
		end
		return dest.landing, C.realms[destination].name
	end
	return target, label
end
return Route
