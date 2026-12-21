local RS = game:GetService("ReplicatedStorage")
local ctx = require(script.Parent.GameContext)
local UI = require(script.Parent.UI)
local Stats = require(RS.Shared.AnimalStats)
local nav = require(script.Parent.Navigation)
local S = ctx.strings
local D,U = UDim2.fromOffset, UDim2.new
local panel, list, capacity, filterBtn, sortBtn, sellBtn, search, countLabel
local filter, sortMode, chosen, confirming = 1,1,{},false
local sale = require(RS.Configs.Economy).SaleSeconds
local wallet = UI.box(ctx.root,"Wallet",D(242,75),D(14,12))
local cash = UI.label(wallet,"Cash","",D(220,34),D(12,5),21,UI.gold,true)
countLabel = UI.label(wallet,"Counts","",D(222,26),D(12,40),14,UI.cream,true)

local function money(value)
	if value >= 1e9 then return string.format("%.2fB",value/1e9) end
	if value >= 1e6 then return string.format("%.2fM",value/1e6) end
	if value >= 10000 then return string.format("%.1fk",value/1000) end
	return tostring(value)
end
local function totals()
	local p=ctx.profile
	if not p then return end
	local sum,placed = 0,0
	for _,a in p.animals do
		if a.slot then
			placed+=1
			sum+=Stats.income(a)
		end
	end
	cash.Text = "$"..money(p.cash).."     +"..string.format(S.PerSecond,sum)
	countLabel.Text = string.format(S.Capacity,#p.animals-placed,p.inventoryCapacity,placed,p.plotCapacity)
	if capacity then capacity.Text=countLabel.Text end
end

local function nextSlot()
	local used={}
	for _,a in ctx.profile.animals do
		if a.slot then used[a.slot]=true end
	end
	for i=1,ctx.profile.plotCapacity do
		if not used[i] then return i end
	end
	return nil
end

local function close()
	if not panel then return end
	panel:Destroy()
	panel,list,capacity,chosen,confirming = nil,nil,nil,{},false
	ctx.busy=false
end

local function updateSale()
	local total,n=0,0
	for _,price in chosen do
		n+=1
		total+=price
	end
	sellBtn.Text = if confirming then string.format(S.Confirm,total) else string.format(S.Sell,n)
	sellBtn.BackgroundColor3 = if n>0 then UI.red else UI.muted
end

local function refresh()
	totals()
	if not panel or not ctx.profile then return end
	confirming=false
	local rows = {}
	local query=string.lower(search.Text)
	for _,a in ctx.profile.animals do
		if filter==2 and a.slot or filter==3 and not a.slot or filter==4 and not a.favorite then continue end
		if not string.find(string.lower(S.Species[a.speciesId]),query,1,true) then continue end
		table.insert(rows,a)
	end
	table.sort(rows,function(a,b)
		local function order(x)
			if sortMode==2 then return x.capturedAt end
			if sortMode==3 then return x.rarity end
			return Stats.income(x)
		end
		if order(a)==order(b) then return a.id < b.id end
		return order(a)>order(b)
	end)
	filterBtn.Text=S.Filters[filter]
	sortBtn.Text=S.Sort[sortMode]
	list:ClearAllChildren()
	list.CanvasSize=U(0,0,0,68*#rows)
	if #rows==0 then UI.label(list,"Empty",S.Empty,U(1,0,0,60),D(0,22),18,UI.muted) end
	for i,a in rows do
		local price = Stats.income(a)
		local row = UI.box(list,"Animal"..i,U(1,-12,0,60),D(2,2+(i-1)*68),UI.teal)
		local tint = UI.rarity[a.rarity]
		UI.label(row,"Species",S.Species[a.speciesId].."   ·   "..S.Rarities[a.rarity],D(248,25),D(15,5),16,tint,true)
		UI.label(row,"Traits",S.Size[a.sizeId].."  /  "..S.Mutation[a.mutationId],D(220,22),D(15,30),14,UI.muted,true)
		UI.label(row,"Rate",string.format(S.PerSecond,price),D(109,24),D(252,6),17,UI.mint)
		UI.label(row,"Slot",a.slot and string.format(S.Slot,a.slot) or S.Stored,D(109,22),D(252,31),13)
		UI.button(row,"Favorite",a.favorite and S.Favorite or S.Regular,D(46,39),D(380,10),
			a.favorite and UI.gold or UI.cream,function()
				ctx.remotes.FavoriteRequest:FireServer(a.id)
			end)
		UI.button(row,"Equip",a.slot and S.Unequip or S.Equip,D(112,39),D(440,10),UI.mint,function()
			local slot = a.slot and 0 or nextSlot()
			if not slot then
				ctx.notify(S.Reason.NoSlot,UI.red)
				return
			end
			ctx.remotes.EquipRequest:FireServer(a.id,slot)
		end)
		if not a.favorite and not a.slot then
			local selectBtn
			selectBtn=UI.button(row,"Select",chosen[a.id] and "✓" or "+",D(46,39),D(567,10),chosen[a.id] and UI.red or UI.cream,function()
				chosen[a.id]=if chosen[a.id] then nil else price*sale
				confirming=false
				selectBtn.Text=chosen[a.id] and "✓" or "+"
				selectBtn.BackgroundColor3=chosen[a.id] and UI.red or UI.cream
				updateSale()
			end)
		end
	end
	updateSale()
end

local function open(forSale)
	if panel then
		close()
		return
	end
	if ctx.busy or not ctx.profile then return end
	ctx.setAim(false)
	nav.cancel()
	ctx.busy=true
	ctx.closeMenu=close
	if forSale==true then filter=2 end
	panel=UI.modal(ctx.root,"Inventory",684,455)
	UI.label(panel,"Title",S.Inventory,D(180,36),D(21,12),26,UI.gold,true)
	capacity=UI.label(panel,"Capacity","",D(320,32),D(248,14),16,UI.muted)
	UI.button(panel,"Close","×",D(42,37),D(625,11),UI.cream,close)
	search=UI.round(UI.new(panel,"TextBox",{
		Size=D(265,38), Position=D(20,59), PlaceholderText=S.Search, Text="", ClearTextOnFocus=false,
		BackgroundColor3=UI.deep, TextSize=17, TextColor3=UI.cream, PlaceholderColor3=UI.muted, Font=Enum.Font.GothamMedium,
	}),10)
	filterBtn=UI.button(panel,"Filter","",D(174,38),D(297,59),UI.cream,function()
		filter=filter%#S.Filters+1
		chosen={}
		refresh()
	end)
	sortBtn=UI.button(panel,"Sort","",D(181,38),D(483,59),UI.cream,function()
		sortMode=sortMode%#S.Sort+1
		refresh()
	end)
	list=UI.new(panel,"ScrollingFrame",{Name="Rows",Position=D(19,111),Size=D(648,268),
		ScrollBarThickness=5,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarImageColor3=UI.gold})
	UI.button(panel,"Best",S.Best,D(199,43),D(20,395),UI.mint,function() ctx.remotes.BestRequest:FireServer() end)
	UI.button(panel,"Cancel",S.Cancel,D(120,43),D(231,395),UI.cream,function()
		chosen={}
		refresh()
	end)
	sellBtn=UI.button(panel,"Sale","",D(298,43),D(366,395),UI.red,function()
		if not next(chosen) then return end
		if not confirming then
			confirming=true
			updateSale()
			return
		end
		local ids={}
		for id in chosen do table.insert(ids,id) end
		confirming=false
		ctx.remotes.SellRequest:FireServer(ids)
	end)
	search:GetPropertyChangedSignal("Text"):Connect(function()
		chosen={}
		refresh()
	end)
	refresh()
end
ctx.inventory=open
local bag = UI.button(ctx.root,"Bag",S.Inventory,D(114,40),D(14,98),UI.gold,open)
local home = UI.button(ctx.root,"Home",S.Home,D(116,40),D(140,98),UI.mint,function()
	if not ctx.busy then nav.home() end
end)
ctx.changed.Event:Connect(function()
	chosen={}
	refresh()
end)
ctx.remotes:WaitForChild("Balance").OnClientEvent:Connect(function(value)
	if ctx.profile then ctx.profile.cash=value end
	totals()
	if ctx.refreshShop then ctx.refreshShop() end
end)
ctx.remotes:WaitForChild("ActionResult").OnClientEvent:Connect(function(ok,reason,amount)
	local text=S.Reason[reason] or reason
	ctx.notify(if amount then string.format(text,amount) else text,ok and UI.mint or UI.red)
end)
ctx.mode.Event:Connect(function()
	wallet.Visible=not ctx.aiming
	bag.Visible=wallet.Visible
	home.Visible=wallet.Visible
end)
game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
	if processed then return end
	if input.KeyCode==Enum.KeyCode.I then open() end
	if input.KeyCode==Enum.KeyCode.ButtonB and ctx.closeMenu then ctx.closeMenu() end
end)
totals()
return true
