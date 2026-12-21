local RS = game:GetService("ReplicatedStorage")
local Profiles = require(script.Parent.Profiles)
local Stats = require(RS.Shared.AnimalStats)
local config = require(RS.Configs.Economy)
local Inventory = {}

local function find(p,id)
	if type(id) ~= "string" or #id > 64 then return nil end
	for _, a in p.animals do
		if a.id == id then return a end
	end
	return nil
end

function Inventory.equip(p,id,slot)
	local a = find(p,id)
	if not a then return false, "Unknown" end
	if slot == 0 then
		if not a.slot then return false, "Unknown" end
		if Profiles.stored(p) >= p.inventoryCapacity then return false, "Full" end
		a.slot = nil
		return true, "Stored"
	end
	if type(slot) ~= "number" or slot%1 ~= 0 or slot<1 or slot>p.plotCapacity then return false,"NoSlot" end
	for _, other in p.animals do
		if other.slot == slot then return false,"NoSlot" end
	end
	a.slot = slot
	return true,"Equipped"
end

function Inventory.best(p)
	local ranked = table.clone(p.animals)
	table.sort(ranked,function(a,b)
		local ia,ib = Stats.income(a), Stats.income(b)
		if ia == ib then return a.id < b.id end
		return ia > ib
	end)
	for i,a in ranked do
		a.slot = if i <= p.plotCapacity then i else nil
	end
	return true,"Best"
end

function Inventory.favorite(p,id)
	local a = find(p,id)
	if not a then return false,"Unknown" end
	a.favorite = not a.favorite
	return true, if a.favorite then "Liked" else "Unliked"
end

-- Valida o lote inteiro antes de remover o primeiro registro.
function Inventory.sell(p,ids)
	if type(ids) ~= "table" or #ids < 1 or #ids > 50 then return false, "Unknown" end
	local chosen, amount, count = {},0,0
	for index,id in ids do
		count += 1
		if count>50 or type(index)~="number" or index<1 or index>#ids or index%1~=0 then return false,"Unknown" end
		local a = find(p,id)
		if not a or chosen[id] then return false,"Unknown" end
		if a.favorite or a.slot then return false,"Protected" end
		chosen[id] = true
		amount += Stats.income(a)*config.SaleSeconds
	end
	if count ~= #ids then return false,"Unknown" end
	for i=#p.animals,1,-1 do
		if chosen[p.animals[i].id] then table.remove(p.animals,i) end
	end
	p.cash += amount
	return true,"Sold",amount
end
return Inventory
