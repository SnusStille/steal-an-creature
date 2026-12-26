-- Array positions are permanent save IDs. Append species, never reorder.
local C = {}
C.realms = {
	{ name = "Emerald Forest", angle = 0, need = 0, guardian = "Briar Watch", speed = 15, color = "82F2AA" },
	{ name = "Crystal Caverns", angle = 60, need = 2, guardian = "Prism Watch", speed = 18, color = "8DDBFF" },
	{ name = "Forgotten Jungle", angle = -60, need = 5, guardian = "Sun Watch", speed = 20, color = "FFC66A" },
}
C.rarity = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Secret", "Divine" }
C.stages = { "Baby", "Adult", "Ascended" }
C.abilities = {
	Fleet = "+2 / 3 / 4 travel speed",
	Shell = "One rescue • 1 / 2 / 3 s grace",
	Bloom = "+1 / 2 / 3 nectar per pulse",
	Gust = "Dash recharges 1 / 2 / 3 s sooner",
}
-- name, field classification, ability, coat, trim, distinctive markings
C.species = {
	{ "Sporeling Frog", 1, "Shell", "70DFA5", "FF986D", "FFEFB9" },
	{ "Mossy Bushfox", 2, "Fleet", "E88948", "85D457", "FFF0CE" },
	{ "Bark Golem", 3, "Bloom", "AD714C", "77D697", "FDD065" },
	{ "Flora Griffin", 4, "Gust", "FFDA77", "EC728E", "FFF6DD" },
	{ "Ancient Antler", 5, "Bloom", "E39B61", "F5D778", "B2F1CC" },
	{ "Emerald Stalker", 6, "Shell", "278675", "91F4BB", "FADB72" },
	{ "Opal Bat", 1, "Gust", "A183EA", "FE9FCD", "FFF6EE" },
	{ "Quartz Kid", 2, "Fleet", "9CD9FF", "A284E8", "FFFFE6" },
	{ "Geode Snail", 3, "Shell", "649FCC", "ED96F4", "A0F9EE" },
	{ "Lumen Ray", 4, "Gust", "53B6E9", "BD90F9", "EBFCFF" },
	{ "Echo Lynx", 5, "Fleet", "7C88D7", "5FE9DE", "F5EDFF" },
	{ "Crown Wyrm", 6, "Shell", "8254B9", "7ADBFA", "FCE889" },
	{ "Pollen Finch", 1, "Bloom", "FFE061", "F6864E", "FAF8C3" },
	{ "Fig Bandit", 2, "Fleet", "D6865F", "724761", "FFEDCD" },
	{ "Orchid Mantis", 3, "Gust", "F485AD", "9DDE76", "FFEAB7" },
	{ "Temple Tusk", 4, "Shell", "7BB1AD", "F1AE55", "FCF0CC" },
	{ "Sol Cobra", 5, "Bloom", "E78242", "FFE26F", "FFF7C6" },
	{ "Eclipse Ape", 6, "Fleet", "824572", "FF9F50", "FFF1CA" },
	{ "Aurora Jackalope", 7, "Gust", "65DCCF", "F59DDD", "FFF5BD" },
}
C.price = { Boots = { 15, 45, 95 }, Habitat = { 20, 55, 110 }, Lantern = { 35 } }
C.evolution = { 25, 80 }
C.cycle, C.duration, C.goal = 300, 90, 2
C.radius, C.hatchRadius, C.plots = 145, 50, 6
C.nests = { { 0, 109 }, { -23, 122 }, { 25, 126 }, { -32, 153 }, { 31, 157 }, { 0, 181 } }

C.lapLimit = 30
C.course = { "Roots", "Moonwell", "Mist", "Den" }
function C.medal(score)
	return if score <= 70 then "Gold" elseif score <= 95 then "Silver" else "Bronze"
end
function C.realm(id)
	return math.ceil(id / 6)
end
function C.event(now)
	local t = math.floor(now) % C.cycle
	return t < C.duration, (if t < C.duration then C.duration else C.cycle) - t, math.floor(now / C.cycle)
end
function C.count(p)
	local n = 0
	for _ in p.pets do
		n += 1
	end
	return n
end
function C.power(p, ability)
	local pet = p.pets[tostring(p.equip)]
	return if pet and C.species[p.equip][3] == ability then pet.stage else 0
end
function C.income(p)
	local n = 0
	for _, pet in p.pets do
		n += pet.stage
	end
	return n * (1 + p.Habitat) + C.power(p, "Bloom")
end
function C.speed(p)
	local fleet = C.power(p, "Fleet")
	return 17 + p.Boots + (if fleet > 0 then fleet + 1 else 0)
end
function C.quest(p)
	if p.equip == 2 and (p.trail or 0) < 3 then
		return "Bushfox trail  "
			.. (p.trail or 0)
			.. "/3  •  "
			.. ({ "Cross the arch", "Find the Moonwell", "Behind the waterfall" })[(p.trail or 0) + 1]
	end
	local n = C.count(p)
	if n == 0 then
		return "Follow mint lights • take a Forest egg"
	end
	if n < 2 then
		return "Find a second species • unlock Caverns"
	end
	if n < 5 then
		return "Discover " .. n .. "/5 • open Forgotten Jungle"
	end
	if not p.pets["19"] then
		return "Raise Bushfox + Opal Bat to Adult • fuse DNA"
	end
	if n < 19 then
		return "Complete your field journal • " .. n .. "/19"
	end
	return "Journal complete • raise your companions"
end
return C
