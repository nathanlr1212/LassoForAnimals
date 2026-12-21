local RS = game:GetService("ReplicatedStorage")
local ctx = require(script.Parent.GameContext)
local nav = require(script.Parent.Navigation)
local UI = require(script.Parent.UI)
local offers = require(RS.Shared.Offers)
local lassos = require(RS.Configs.Lassos)
local levels = require(RS.Configs.Training).Levels
local map = require(RS.Configs.Map)
local S, D, U = ctx.strings, UDim2.fromOffset, UDim2.new
local panel, wallet, rows, current
local function close()
	if not panel then return end
	panel:Destroy()
	panel, current = nil, nil
	ctx.busy = false
end

local function draw()
	if not panel or not ctx.profile then return end
	local p = ctx.profile
	wallet.Text = string.format(S.Cost,p.cash)
	rows:ClearAllChildren()
	local function row(i, label, sub, price, color, click)
		local box = UI.box(rows,"Row"..i,D(530,54),D(0,(i-1)*62),UI.teal)
		UI.label(box,"Name",label,D(338,35),D(14,sub and 0 or 9),18,UI.cream,true)
		if sub then UI.label(box,"Stats",sub,D(300,18),D(14,31),14,UI.muted,true) end
		UI.button(box,"Choice",price,D(158,37),D(360,8),color,click)
	end
	local function price(cost)
		return string.format(S.Cost,cost), if p.cash<cost then UI.muted else UI.gold
	end
	if current=="Directory" then
		for i,shop in map.Shops do
			row(i,S.Shops[shop.Id],nil,S.Go,UI.mint,function()
				close()
				nav.to(21*math.sign(shop.X),shop.Z,function() ctx.notify(S.AtStore) end)
			end)
		end
	elseif current=="Lassos" then
		for i,id in lassos.Order do
			local item = lassos.Items[id]
			local owned = p.ownedLassos[id]
			local caption, color = price(item.cost)
			if owned then
				local using = id==p.equippedLasso
				caption, color = using and S.InUse or S.Equip, using and UI.muted or UI.mint
			end
			local sub = if item.dice==1 then string.format(S.OneDie,item.cooldown) else string.format(S.Stats,item.dice,item.cooldown)
			row(i,S.LassoNames[id],sub,caption,color,function()
				if id==p.equippedLasso then return end
				local request = if owned then ctx.remotes.EquipLassoRequest else ctx.remotes.BuyRequest
				request:FireServer(id)
			end)
		end
	else
		local items = offers.nextUpgrades(p)
		for i,item in items do
			local title
			if item.field=="trainingLevel" then
				title = string.format(S.DummyOffer,string.lower(S.Dummies[item.value]),levels[item.value].gain)
			else
				title = string.format(if item.field=="plotCapacity" then S.BaseOffer else S.BagOffer,item.value)
			end
			local caption, color = price(item.cost)
			row(i,title,nil,caption,color,function() ctx.remotes.BuyRequest:FireServer(item.id) end)
		end
		if #items==0 then UI.label(rows,"Max",S.Max,D(530,56),D(0,0),19) end
	end
end

local function open(name)
	if ctx.busy or not ctx.profile then return end
	if name=="Sell" then
		ctx.inventory(true)
		return
	end
	ctx.setAim(false)
	nav.cancel()
	ctx.busy = true
	ctx.closeMenu = close
	current = name
	local title = S.Shops[name] or S.Store
	panel = UI.modal(ctx.root,"Store",570,name=="Lassos" and 452 or 287)
	UI.label(panel,"Title",title,D(265,40),D(20,9),24,UI.gold,true)
	wallet = UI.label(panel,"Money","",D(205,40),D(295,9),18,UI.mint)
	UI.button(panel,"Close","×",D(40,36),D(512,11),UI.cream,close)
	rows = UI.new(panel,"Frame",{Name="Rows",Position=D(20,61),Size=U(1,-40,1,-68),BackgroundTransparency=1})
	if name=="Directory" then
		UI.label(panel,"Help",S.WalkTo,D(530,28),D(20,249),16,UI.muted)
	end
	draw()
end

local button = UI.button(ctx.root,"Shops",S.Store,D(242,40),D(14,149),UI.cream,function() open("Directory") end)
ctx.mode.Event:Connect(function() button.Visible = not ctx.aiming end)
ctx.refreshShop = function()
	if panel then wallet.Text = string.format(S.Cost,ctx.profile.cash) end
end
ctx.changed.Event:Connect(draw)
ctx.remotes:WaitForChild("OpenShop").OnClientEvent:Connect(open)
ctx.player.CharacterRemoving:Connect(close)
return true
