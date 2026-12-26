-- Aim through the centre of a bulkhead before turning into the next habitat.
local C = require(game:GetService("ReplicatedStorage").Bloom.Catalog)
local Route = {}
function Route.waypoint(pos, destination, target, label, carrying, depth)
	local current = math.clamp(1 + math.floor((-pos.Z - C.gate(1)) / 112), 0, 7)
	if destination > 0 and destination > depth then
		local i = depth + 1
		target = Vector3.new(0, 0, -C.gate(i) + 5)
		label = string.format("Gate %02d", i)
		destination = depth
	end
	if destination > current then
		local door = C.gate(current + 1)
		return Vector3.new(0, 0, -door + (if math.abs(pos.X) > 8 then 7 else -8)), C.realms[current + 1].name
	elseif current > destination then
		local door = C.gate(current)
		return Vector3.new(0, 0, -door + (if math.abs(pos.X) > 8 then -7 else 8)),
			if carrying then "Sanctuary" else "Return"
	end
	return target, label
end
return Route
