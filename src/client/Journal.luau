local RS = game:GetService("ReplicatedStorage")
local ctx = require(script.Parent.GameContext)
local UI = require(script.Parent.UI)
local nav = require(script.Parent.Navigation)
local rules = require(RS.Configs.Events)
local levels = require(RS.Configs.Training).Levels
local regions = require(RS.Configs.Biomes)
local animals = require(RS.Configs.Animals)
local S, D, U = ctx.strings, UDim2.fromOffset, UDim2.new
local page, menu, section, rows, reset = 1,nil,nil,{},nil

local strip = UI.box(ctx.root,"Guide",D(362,71),U(.5,-181,0,12))
local timer = UI.label(strip,"Timer","",D(350,30),D(6,5),17,UI.gold)
local guide = UI.label(strip,"Step","",D(350,29),D(6,34),15)
local function close()
	if not menu then return end
	menu:Destroy()
	menu,section,reset,rows = nil,nil,nil,{}
	ctx.busy = false
end

local function reward(parent,id,amount,pos)
	return UI.button(parent,"Claim",string.format(S.Claim,amount),D(191,38),pos,UI.gold,function()
		ctx.remotes.ClaimRequest:FireServer(id)
	end)
end
local function availability(btn,done,claimed,amount)
	btn.Text = if claimed then S.Claimed elseif done then string.format(S.Claim,amount) else S.Pending
	btn.BackgroundColor3 = if claimed then UI.mint elseif done then UI.gold else UI.muted
	btn.Interactable = done and not claimed
end

local function update()
	local p = ctx.profile
	if not p then return end
	local now = math.floor(workspace:GetServerTimeNow())
	local event, ends = rules.current(now)
	local left = ends-now
	timer.Text = string.format(S.Timer,S.Event[event or "Rest"],math.floor(left/60),left%60)
	local step = S.Tutorial[p.tutorialStep]
	guide.Text = step and string.format(S.Guide,p.tutorialStep,step) or ""
	strip.Size = D(362,step and 71 or 40)
	strip.Visible = not ctx.aiming and not ctx.busy
	-- Em tela estreita, desloca as instruções para baixo dos dois painéis superiores.
	strip.Position = ctx.root.AbsoluteSize.X/ctx.root.UIScale.Scale<910 and U(.5,-181,0,255) or U(.5,-181,0,12)
	local train = ctx.root:FindFirstChild("Train")
	if train then train.Text = string.format(S.Train,levels[p.trainingLevel].gain*(event=="Training" and 2 or 1)) end
	if section~="Quests" then return end
	local q = p.quests
	local seconds = 86400-now%86400
	reset.Text = string.format(S.Reset,math.floor(seconds/3600),math.floor(seconds/60)%60)
	for i,r in rules.Daily do
		local value = q[r.id] or q.seconds
		local divisor = q[r.id] and 1 or 60
		rows[i].count.Text = string.format(S.Counter,math.floor(math.min(r.target,value)/divisor),r.target/divisor)
		availability(rows[i].button,value>=r.target,q.claimed[r.id],r.amount)
	end
end

local function silhouette(parent,id,known)
	local view = UI.new(parent,"ViewportFrame",{Size=D(115,154),Position=D(1,4),BackgroundTransparency=1,
		Ambient=Color3.fromHex("d2e4ef"),LightDirection=Vector3.new(-.5,-1,-.7)})
	local model = RS.AnimalVisuals[id]:Clone()
	if not known then
		for _,p in model:GetDescendants() do
			if p:IsA("BasePart") then p.Color = UI.deep end
		end
		view.LightColor = Color3.new()
	end
	local world = Instance.new("WorldModel",view)
	model:PivotTo(CFrame.new())
	model.Parent = world
	local center, size = model.Geometry:GetBoundingBox()
	local pos = center.Position
	local cam = UI.new(view,"Camera",{
		FieldOfView=36, CFrame=CFrame.lookAt(pos+Vector3.new(1,.42,1.3).Unit*size.Magnitude*2.16,pos),
	})
	view.CurrentCamera = cam
end

local function book()
	local body = menu:FindFirstChild("Page")
	if body then body:Destroy() end
	body = UI.new(menu,"Frame",{Name="Page",BackgroundTransparency=1,Size=D(665,325),Position=D(10,55)})
	local p,region = ctx.profile,regions[page].Id
	local n = 0
	for i,a in animals[region] do
		local known = p.discoveredSpecies[a.id]
		if known then n+=1 end
		local card = UI.box(body,"Animal"..i,D(117,218),D(10+(i-1)*132,42),UI.teal)
		silhouette(card,a.id,known)
		local label = UI.label(card,"Species",known and S.Species[a.id] or S.UnknownSpecies,D(111,36),D(3,148),14)
		label.TextWrapped=true
		label.TextTruncate=Enum.TextTruncate.None
		UI.label(card,"Rank",S.Rarities[a.rarity],D(115,24),D(1,186),13,UI.rarity[a.rarity])
	end
	UI.label(body,"Region",string.format(S.Found,S.Biomes[region],n),D(416,36),D(124,-3),21,UI.mint)
	local claim = reward(body,"Index:"..region,rules.Collection[page],D(238,277))
	availability(claim,n==5,p.claimedRewards["Index:"..region],rules.Collection[page])
end

local function open(name)
	if ctx.busy or not ctx.profile then return end
	ctx.setAim(false)
	nav.cancel()
	ctx.busy,ctx.closeMenu,section = true,close,name
	menu = UI.modal(ctx.root,"Journal",684,name=="Index" and 392 or 446)
	UI.label(menu,"Title",name=="Index" and S.Index or S.Daily,D(342,40),D(21,10),23,UI.gold,true)
	UI.button(menu,"Close","×",D(42,37),D(625,11),UI.cream,close)
	if name=="Index" then
		for _,dir in {-1,1} do
			UI.button(menu,dir<0 and "Previous" or "Next",dir<0 and "◀" or "▶",D(71,38),D(dir<0 and 20 or 593,330),UI.cream,function()
				page=(page-1+dir)%#regions+1
				book()
			end)
		end
		book()
	else
		reset = UI.label(menu,"Timer","",D(250,34),D(352,14),15,UI.muted)
		for i,row in rules.Daily do
			local box = UI.box(menu,row.id,D(640,53),D(21,61+(i-1)*63),UI.teal)
			UI.label(box,"Goal",S.Tasks[row.id],D(260,43),D(11,5),17,UI.cream,true)
			rows[i] = {count=UI.label(box,"Count","",D(133,44),D(278,5),16,UI.mint),
				button=reward(box,row.id,row.amount,D(438,7))}
		end
	end
	update()
end

local index = UI.button(ctx.root,"Index",S.Index,D(113,40),D(14,200),UI.mint,function() open("Index") end)
local quests = UI.button(ctx.root,"Quests",S.Quests,D(116,40),D(140,200),UI.cream,function() open("Quests") end)
ctx.mode.Event:Connect(function()
	index.Visible,quests.Visible = not ctx.aiming,not ctx.aiming
	update()
end)
ctx.remotes:WaitForChild("Progress").OnClientEvent:Connect(function(q,step)
	if not ctx.profile then return end
	ctx.profile.quests,ctx.profile.tutorialStep = q,step
	update()
end)
ctx.changed.Event:Connect(function()
	if section=="Index" then book() end
	update()
end)
task.spawn(function()
	while ctx.root.Parent do
		update()
		task.wait(.5)
	end
end)
return true
