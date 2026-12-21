local cfg = script.Parent.Parent.Configs
local sizes = require(cfg.Sizes)
local mutations = require(cfg.Mutations)
local animals = require(cfg.Animals)
local stats = {}
function stats.income(a)
	local species = animals[a.biomeId][a.rarity]
	assert(species.id == a.speciesId)
	return math.round(species.income * sizes[a.sizeId].multiplier * mutations[a.mutationId].multiplier)
end
function stats.decorate(model, a)
	model:ScaleTo(sizes[a.sizeId].scale)
	local tint = mutations[a.mutationId].tint
	if not tint then return end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local _,_,light = p.Color:ToHSV()
			if light > .3 then
				p.Color = p.Color:Lerp(Color3.fromHex(tint), .65)
				p.Material = if a.mutationId > 3 then Enum.Material.Glass else Enum.Material.Metal
			end
		end
	end
end
return stats
