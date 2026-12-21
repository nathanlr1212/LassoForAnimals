local RS = game:GetService("ReplicatedStorage")
local map = require(RS.Configs.Map)
local distance = require(RS.Configs.Economy).ShopDistance
local S = require(RS.Shared.Strings)
local offers = require(RS.Shared.Offers)
local lassos = require(RS.Configs.Lassos)
local shops = {}
local counters = {}

function shops.near(player, name)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local human = char and char:FindFirstChildOfClass("Humanoid")
	local counter = counters[name]
	return root and human and human.Health>0 and counter and (root.Position-counter.Position).Magnitude <= distance
end

function shops.start(open)
	for _,shop in map.Shops do
		local stall = workspace.GeneratedMap.LassoWorld.Shops[shop.Id]
		local counter = stall.Countertop
		counters[shop.Id] = counter
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "ShopPrompt"
		prompt.ActionText = shop.Id=="Sell" and S.SellItems or S.Browse
		prompt.ObjectText = S.Shops[shop.Id]
		prompt.MaxActivationDistance = distance - 1
		prompt.RequiresLineOfSight = false
		prompt.Parent = counter
		prompt.Triggered:Connect(function(player)
			if shops.near(player,shop.Id) then open(player,shop.Id) end
		end)
	end
end

function shops.equip(profile, id)
	if type(id)~="string" or not profile.ownedLassos[id] or not lassos.Items[id] then return false,"Unknown" end
	profile.equippedLasso = id
	return true,"Switched"
end

function shops.purchase(profile, id, shop)
	local item = offers.find(profile, id)
	if not item then return false,"Unknown" end
	if item.shop ~= shop then return false,"Visit" end
	if profile.ownedLassos[id] then return false,"Owned" end
	if profile.cash < item.cost then return false,"Poor" end
	profile.cash -= item.cost
	if item.shop == "Lassos" then
		profile.ownedLassos[id] = true
		profile.equippedLasso = id
		return true,"Bought"
	end
	profile[item.field] = item.value
	return true,"Upgrade"
end

function shops.buy(session, id)
	local offer = offers.find(session.profile,id)
	if not offer then return false,"Unknown" end
	if not shops.near(session.player,offer.shop) then return false,"Visit" end
	return shops.purchase(session.profile,id,offer.shop)
end

function shops.createTool(id)
	local tool = game.ServerStorage.LassoModels[id]:Clone()
	tool.Name = S.LassoNames[id]
	tool:SetAttribute("LassoId",id)
	return tool
end
return shops
