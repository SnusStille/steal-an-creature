-- Array positions are permanent save IDs. Append species, never reorder.
local C = {}
C.realms = {
	{ name = "Emerald Forest", angle = 0, need = 0, guardian = "Briar Watch", speed = 15, color = "82F2AA" },
	{ name = "Crystal Caverns", angle = 60, need = 2, guardian = "Prism Watch", speed = 18, color = "8DDBFF" },
	{ name = "Forgotten Jungle", angle = -60, need = 5, guardian = "Sun Watch", speed = 20, color = "FFC66A" },
	{ name = "Frozen Kingdom", need = 0, guardian = "Snow Watch", speed = 18, color = "91EDFF" },
	{ name = "Inferno Valley", need = 0, guardian = "Ash Watch", speed = 19, color = "FF8159" },
	{ name = "Sky Islands", need = 0, guardian = "Cloud Watch", speed = 20, color = "FDE18F" },
	{ name = "The Void", need = 0, guardian = "Dark Watch", speed = 21, color = "D389FF" },
}
C.rarity = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Eternal", "Divine" }
C.stages = { "Baby", "Adult", "Ascended" }
C.abilities = {
	Fleet = "+2 / 3 / 4 run speed",
	Shell = "One rescue • 1 / 2 / 3 s grace",
	Bloom = "+1 / 2 / 3 nectar per 10s",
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
	{ "Rime Hare", 1, "Gust", "96D7FF", "AC78E1", "F2FFFC" },
	{ "Crown Walrus", 5, "Shell", "42619A", "FFE27A", "D6FAFF" },
	{ "Kiln Moth", 3, "Bloom", "E75750", "FF9F2C", "FFFF96" },
	{ "Cinder Drake", 6, "Fleet", "912836", "FF522A", "FFD891" },
	{ "Cirrus Koi", 4, "Gust", "5CA7E0", "FFC95F", "F6FEFE" },
	{ "Aurora Kite", 5, "Fleet", "8A70EE", "41EEEC", "FCF4E2" },
	{ "Orbit Imp", 4, "Shell", "714DAB", "FF7DA6", "B7EBFF" },
	{ "Null Hydra", 6, "Bloom", "51528A", "7BFFEF", "E291FF" },
	{ "Eclipse Lynx", 7, "Fleet", "724990", "FF8B57", "FDF18E" },
	{ "Zenith Seraph", 8, "Gust", "E1A44B", "9AFDFB", "FFFAED" },
}
C.price = { Boots = { 15, 350, 2400 }, Habitat = { 70, 680, 4800 }, Lantern = { 35 } }
C.evolution = { 45, 460 }
C.cycle, C.duration, C.goal = 300, 90, 2
C.radius, C.hatchRadius, C.plots = 145, 50, 6
C.nests = { { 0, 109 }, { -23, 122 }, { 25, 126 }, { -32, 153 }, { 31, 157 }, { 0, 181 } }

C.lapLimit = 30
C.course = { "Roots", "Moonwell", "Mist", "Den" }
function C.medal(score)
	return if score <= 70 then "Gold" elseif score <= 95 then "Silver" else "Bronze"
end
C.departments = {
	{ 1, 2, 3, 4, 5, 6 },
	{ 7, 8, 9, 10, 11, 12 },
	{ 13, 14, 15, 16, 17, 18 },
	{ 20, 21 },
	{ 22, 23 },
	{ 24, 25, 29 },
	{ 26, 27, 28 },
	{ 19 },
}
C.durability = { 12, 55, 165, 410, 850, 1550, 2650 }
C.floorColor = { "65B580", "5D588C", "6D9E66", "93C9DC", "6D4245", "94BCD9", "383157" }
C.doorMaterials = { "WoodPlanks", "Slate", "DiamondPlate", "Ice", "CorrodedMetal", "Metal", "Basalt" }
C.round = { open = 286, warn = 30, critical = 10, fall = 7, rise = 7 }
C.events = {
	"Standard",
	"Golden Facility",
	"Crystal Outbreak",
	"Frozen Facility",
	"Toxic Mutation",
	"Cosmic Anomaly",
	"Giant Encounter",
}
C.tints = { "FFFFFF", "FFE18C", "BA9CFF", "87EFFF", "BAFF67", "FE84EB", "FF9966" }
C.mutations = { "Natural", "Gilded", "Prism", "Frost", "Venom", "Cosmic", "Giant" }
C.sellable = { 3, 4, 5, 6 }
C.sellPrice = { [3] = 3, [4] = 6, [5] = 5, [6] = 12 }
C.bag = {
	{ "Ember egg", "Eggs", "Open for five nectar. A bonus from rescue combos.", 2 },
	{ "Training band", "Equipment", "Each band adds 10% training XP. Stack up to three.", 3 },
	{ "Amber", "Resources", "Spend 3 amber to craft a training band.", 1 },
	{ "Power plum", "Consumables", "Eat to gain two permanent strength.", 2 },
	{ "Moon dust", "Evolution", "Spend two for a 10 nectar evolution discount.", 4 },
	{ "Access chip", "Special", "Use near a door for 50 extra damage.", 5 },
}
local homes = {}
for i, ids in C.departments do
	for _, id in ids do
		homes[id] = i
	end
end
function C.realm(id)
	return homes[id]
end
-- Habitat crests depend on permanent species IDs, including the two
-- occasional encounters. Recompute from the journal for older saves.
function C.completion(p, zone)
	local owned = 0
	for _, id in C.departments[zone] do
		if p.pets[tostring(id)] then
			owned += 1
		end
	end
	return owned, #C.departments[zone]
end
function C.crests(p)
	local mask, n = 0, 0
	for zone in C.realms do
		local have, total = C.completion(p, zone)
		if have == total then
			mask += 2 ^ (zone - 1)
			n += 1
		end
	end
	return mask, n
end
function C.gate(i)
	return 89 + (i - 1) * 112
end
function C.center(i)
	return C.gate(i) + 56
end
function C.sealed(id)
	return id <= 18 and id % 6 == 0
end
function C.clock(t, start)
	local cfg = C.round
	local cycle = cfg.open + cfg.fall + cfg.rise
	local elapsed = math.max(0, t - start)
	local index = math.floor(elapsed / cycle)
	local phase = elapsed % cycle
	local left = cfg.open - phase
	local key = if left <= -cfg.fall
		then "Rebuilding"
		elseif left <= 0 then "Collapse"
		elseif left <= cfg.critical then "Critical"
		elseif left <= cfg.warn then "Warning"
		else "Open"
	return index, key, left, phase
end
function C.speciesIncome(id, pet)
	local base = pet.stage * (1 + (C.species[id][2] - 1) * 0.25 + math.max(0, C.realm(id) - 3) * 0.35)
		+ (if (pet.variant or 1) > 1 then 1 else 0)
	return math.round(base * (pet.size or 100) * (if pet.blessed then 1.25 else 1)) / 100
end
C.rareIds = { 29, 28 }
C.chances = { [28] = 20, [29] = 8 }
function C.sighting(id)
	return C.rarity[C.species[id][2]] .. "  •  " .. C.realms[C.realm(id)].name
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
-- Only the equipped species grants its signature. Other Gust, Bloom and
-- Shell pets keep their own standard effects.
local function effect(id, stage)
	if stage <= 0 then
		return 0
	end
	if id == 4 then
		return stage * 2
	end
	if id == 5 then
		return 2 + stage * 2
	end
	if id == 6 then
		return 4 + stage * 2
	end
	return 0
end
function C.fireRadius(p)
	return 12 + (if p.equip == 4 then effect(4, C.power(p, "Gust")) else 0)
end
function C.shelter(p)
	return if p.equip == 5 then effect(5, C.power(p, "Bloom")) else 0
end
function C.repel(p)
	return if p.equip == 6 then effect(6, C.power(p, "Shell")) else 0
end
C.shelterLimit = 16
function C.signature(id, stage)
	local n = effect(id, stage)
	if id == 4 then
		return "Dash puts out fires within " .. (12 + n) .. " studs"
	end
	if id == 5 then
		return "Douse fires for +" .. n .. "s of Mother protection (max +" .. C.shelterLimit .. "s)"
	end
	if id == 6 then
		return "Shell drives back fire by " .. n .. " studs"
	end
	return C.abilities[C.species[id][3]]
end
function C.income(p)
	local n = 0
	for _, id in p.slots or {} do
		n += C.speciesIncome(id, p.pets[tostring(id)])
	end
	return if n > 0 then n * (1 + p.Habitat) + C.power(p, "Bloom") else 0
end
C.trainingLimit = 50
function C.cost(level)
	return 50 + 18 * level + level * level
end
function C.strikeDelay(p)
	local level = p.tempo or 0
	return 0.40 - 0.01 * math.min(level, 20) - 0.002 * math.max(0, level - 20)
end
function C.speed(p)
	local fleet = C.power(p, "Fleet")
	return 17 + (p.sprint or 0) * 0.30 + p.Boots + (if fleet > 0 then fleet + 1 else 0)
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
		return "Save your first egg"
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
	if n < #C.species then
		return "Complete your field journal • " .. n .. "/" .. #C.species
	end
	return "Index complete • raise your companions"
end
return C
