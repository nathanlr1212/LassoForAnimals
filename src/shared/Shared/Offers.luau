-- O identificador contém o destino da melhoria. Repetir o pedido antigo não compra o próximo nível.
local Configs = script.Parent.Parent.Configs
local economy = require(Configs.Economy)
local levels = require(Configs.Training).Levels
local lassos = require(Configs.Lassos)
local Offers = {}

function Offers.nextUpgrades(profile)
	local rows = {}
	local level = profile.trainingLevel + 1
	if levels[level] then
		table.insert(rows, {id="Training:"..level, field="trainingLevel", value=level, cost=levels[level].cost})
	end
	local slots = profile.plotCapacity
	if slots < economy.MaxSlots then
		local step = slots < 20 and 2 or 5
		local index = (math.min(slots,20)-economy.InitialSlots)/2 + math.max(0,slots-20)/5
		table.insert(rows, {id="Plot:"..(slots+step), field="plotCapacity", value=slots+step,
			cost=economy.FirstExpansion*2^index})
	end
	local capacity = profile.inventoryCapacity + economy.StorageStep
	local stage = (profile.inventoryCapacity-economy.InitialStorage)/economy.StorageStep
	local price = economy.FirstStorage*2^stage
	-- Evita preços que excedam a precisão inteira do Luau.
	if price < 2^53 then
		table.insert(rows, {id="Storage:"..capacity, field="inventoryCapacity", value=capacity, cost=price})
	end
	return rows
end

function Offers.find(profile, id)
	if type(id)~="string" or #id>32 then return nil end
	if lassos.Items[id] then return {id=id, cost=lassos.Items[id].cost, shop="Lassos"} end
	for _, item in Offers.nextUpgrades(profile) do
		if item.id == id then
			item.shop = "Upgrades"
			return item
		end
	end
	return nil
end
return Offers
