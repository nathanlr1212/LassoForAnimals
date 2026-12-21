--!strict
-- Intervalos contíguos do caminho. Os marcos são os de BALANCING.md.
local map = require(script.Parent.Map)
local road = map.Road
local ranges = { 0, 150, 750, 3000, 15000, 75000, 300000, 1000000, 5000000 }

local function region(index: number, id: string, floor: string, bank: string, ridge: string, accent: string)
	local startZ = road.StartZ + (index - 1) * road.Length
	return table.freeze({
		Id = id, StartZ = startZ, EndZ = startZ + road.Length,
		EntryRange = ranges[index], EndRange = ranges[index + 1],
		Floor = Color3.fromHex(floor), Bank = Color3.fromHex(bank),
		Ridge = Color3.fromHex(ridge), Accent = Color3.fromHex(accent),
	})
end

return table.freeze({
	region(1, "Farm",    "da9f62", "89cd47", "49965a", "ffe781"),
	region(2, "Desert",  "ffd679", "efa451", "c97546", "fff1ad"),
	region(3, "Haunted", "9582ac", "665783", "423e65", "eb974e"),
	region(4, "Robotic", "7891ab", "485471", "334760", "43f5eb"),
	region(5, "Jungle",  "b8ba59", "33a558", "1d704b", "cbf253"),
	region(6, "Sakura",  "f5bcac", "ed96b6", "b66897", "fff1ee"),
	region(7, "Ocean",   "56d8da", "259ebf", "237db0", "e2ffff"),
	region(8, "Snow",    "edf9ff", "a8d8f3", "729ac4", "ffffff"),
})
