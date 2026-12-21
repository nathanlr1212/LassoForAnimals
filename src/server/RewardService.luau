local cfg = game.ReplicatedStorage.Configs
local regions = require(cfg.Biomes)
local animals = require(cfg.Animals)
local rules = require(cfg.Events)
local quest = require(script.Parent.QuestService)
local Reward = {}

local function grant(profile,claimed,id,amount)
	if claimed[id] then return false,"AlreadyClaimed" end
	claimed[id] = true
	profile.cash += amount
	return true,"Rewarded",amount
end

function Reward.claim(p,id,now)
	if type(id)~="string" or #id>36 then return false,"Unknown" end
	local daily = quest.daily(p,now)
	for _,row in rules.Daily do
		if id==row.id then
			local value = daily[id] or daily.seconds
			if value<row.target then return false,"NotReady" end
			return grant(p,daily.claimed,id,row.amount)
		end
	end
	for i,region in regions do
		if id=="Index:"..region.Id then
			for _,species in animals[region.Id] do
				if not p.discoveredSpecies[species.id] then return false,"NotReady" end
			end
			return grant(p,p.claimedRewards,id,rules.Collection[i])
		end
	end
	return false,"Unknown"
end
return Reward
