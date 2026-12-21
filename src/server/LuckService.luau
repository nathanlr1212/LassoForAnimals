local configs = game.ReplicatedStorage.Configs
local HttpService = game:GetService("HttpService")
local lassos = require(configs.Lassos)
local sizes = require(configs.Sizes)
local mutations = require(configs.Mutations)
local events = require(configs.Events)
local random = Random.new()
local Luck = {}

function Luck.pick(options, luck, unit)
	local weights = {}
	local total = 0
	for i,v in options do
		local w = v.weight * math.clamp(luck,1,lassos.MaxLuck)^((i-1)/4)
		weights[i] = w
		total += w
	end
	local offset = unit * total
	for i,weight in weights do
		offset -= weight
		if offset < 0 or i == #options then return i, weight/total end
	end
	error("Tabela de sorte vazia")
end

function Luck.roll(item, profile)
	local dice, luck = {}, 1
	for i=1,lassos.Items[profile.equippedLasso].dice do
		dice[i] = lassos.Faces[random:NextInteger(1,#lassos.Faces)]
		luck = math.min(lassos.MaxLuck,luck*dice[i])
	end
	local event = events.current(workspace:GetServerTimeNow())
	if event=="Luck" then luck = math.min(lassos.MaxLuck,2*luck) end
	local size, ps = Luck.pick(sizes,luck,random:NextNumber())
	local mutation, pm = Luck.pick(mutations,event=="Mutations" and 2*luck or luck,random:NextNumber())
	return {
		id=HttpService:GenerateGUID(false), speciesId=item.speciesId, biomeId=item.biomeId,
		rarity=item.rarity, sizeId=size, mutationId=mutation, capturedAt=os.time(),
		favorite=false, conditionalChance=ps*pm, luck=luck,
	},dice
end
return Luck
