--!strict
local biomes = require(script.Parent.Parent.Configs.Biomes)
local Range = {}
function Range.toZ(value: number): number
	assert(value == value)
	for _, region in biomes do
		if value <= region.EndRange then
			local alpha = math.clamp((value-region.EntryRange)/(region.EndRange-region.EntryRange),0,1)
			return region.StartZ + alpha * (region.EndZ-region.StartZ)
		end
	end
	return biomes[#biomes].EndZ
end

function Range.required(z: number): number
	for _, region in biomes do
		if z <= region.EndZ then
			local alpha = math.clamp((z-region.StartZ)/(region.EndZ-region.StartZ),0,1)
			return math.ceil(region.EntryRange + alpha * (region.EndRange-region.EntryRange))
		end
	end
	return biomes[#biomes].EndRange
end

function Range.progress(value: number)
	for i, region in biomes do
		if value < region.EndRange then
			local nextRegion = biomes[i+1] or region
			return nextRegion.Id, region.EndRange, math.clamp((value-region.EntryRange)/(region.EndRange-region.EntryRange),0,1)
		end
	end
	return biomes[#biomes].Id, biomes[#biomes].EndRange, 1
end
return table.freeze(Range)
