local cfg = game.ReplicatedStorage.Configs
local animals = require(cfg.Animals)
local economy = require(cfg.Economy)
local lassos = require(cfg.Lassos)
local training = require(cfg.Training)
local sizes = require(cfg.Sizes)
local mutations = require(cfg.Mutations)
local Profiles = {}
local version = 2
function Profiles.new()
	return {
		schemaVersion = version, cash = 0, range = 150, trainingLevel = 1,
		ownedLassos = { OldRope = true }, equippedLasso = "OldRope",
		plotCapacity = economy.InitialSlots, inventoryCapacity = economy.InitialStorage, animals = {}, discoveredSpecies = {},
		quests = {}, claimedRewards = {}, settings = {}, tutorialStep = 1, lastSeen = 0,
	}
end
function Profiles.stored(profile)
	local count = 0
	for _, a in profile.animals do
		if not a.slot then count += 1 end
	end
	return count
end

function Profiles.copy(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for k,v in value do result[k] = Profiles.copy(v) end
	return result
end

local function integer(v, minimum)
	return type(v)=="number" and v%1==0 and v>=minimum and v<2^53
end

-- Não descarta registros desconhecidos nem corrige dinheiro por tentativa.
-- Dados inconsistentes devem impedir a escrita para permitir recuperação.
function Profiles.migrate(raw)
	if raw==nil then return Profiles.new() end
	assert(type(raw)=="table")
	local old = raw.schemaVersion
	assert(old==1 or old==version)
	local p = Profiles.copy(raw)
	if old==1 then
		assert(raw.cash~=nil and raw.range~=nil and type(raw.animals)=="table")
		for key,default in Profiles.new() do
			if p[key]==nil then p[key] = default end
		end
		p.schemaVersion = version
	end
	for key,default in Profiles.new() do assert(type(p[key])==type(default),key) end
	assert(integer(p.cash,0) and integer(p.range,0) and integer(p.lastSeen,0))
	assert(integer(p.tutorialStep,1) and training.Levels[p.trainingLevel])
	assert(p.ownedLassos.OldRope and p.ownedLassos[p.equippedLasso])
	for id,owned in p.ownedLassos do assert(owned==true and lassos.Items[id]) end
	local slots = p.plotCapacity
	assert(integer(slots,economy.InitialSlots) and ((slots<=20 and slots%2==0) or slots==25 or slots==30))
	assert(integer(p.inventoryCapacity,economy.InitialStorage) and p.inventoryCapacity%economy.StorageStep==0)
	local occupied, seen, count = {}, {}, 0
	for i,a in p.animals do
		count += 1
		assert(integer(i,1) and i<=#p.animals)
		assert(type(a.id)=="string" and #a.id>0 and #a.id<=64 and not seen[a.id])
		seen[a.id] = true
		local region = animals[a.biomeId]
		local species = region and region[a.rarity]
		assert(species and species.id==a.speciesId and sizes[a.sizeId] and mutations[a.mutationId])
		assert(integer(a.capturedAt,0))
		if old==1 and a.favorite==nil then a.favorite=false end
		assert(type(a.favorite)=="boolean")
		if a.slot~=nil then
			assert(integer(a.slot,1) and a.slot<=slots and not occupied[a.slot])
			occupied[a.slot] = true
		end
		p.discoveredSpecies[a.speciesId] = true
	end
	assert(count==#p.animals and Profiles.stored(p)<=p.inventoryCapacity)
	return p
end
return Profiles
