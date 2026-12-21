local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UI = require(script.Parent.UI)
local ctx = require(script.Parent.GameContext)
local S = ctx.strings
local Stats = require(RS.Shared.AnimalStats)
local D,U,V,C = UDim2.fromOffset, UDim2.new, Vector3.new, CFrame.new
local function block(parent,offset,size,color)
	return UI.new(parent,"Part",{
		Anchored=true,CanCollide=false,CastShadow=false,Color=color,Size=size,CFrame=offset,
		Material=Enum.Material.SmoothPlastic,
	})
end

local function diceModel(scene, face)
	local cube = Instance.new("Model")
	block(cube,C(),Vector3.one*.86,UI.cream)
	for i=1,face do
		local v = (i - (face+1)*.5) * .24
		block(cube,C(v,v,.432),V(.145,.145,.04),UI.ink)
	end
	cube.WorldPivot=C()
	cube.Parent=scene
	return cube
end

local function crate(scene)
	local box = Instance.new("Model")
	local wood, trim = Color3.fromHex("a45c32"), Color3.fromHex("edb16b")
	block(box,C(),V(4,2.7,2.8),wood)
	for _,sign in {-1,1} do
		block(box,C(1.81*sign,0,1.44),V(.3,2.72,.15),trim)
		block(box,C(0,1.18*sign,1.45),V(4,.28,.2),trim)
		block(box,C(0,0,1.47)*CFrame.Angles(0,0,.57*sign),V(4,.23,.12),trim)
	end
	block(box,C(0,0,1.62),V(.57,.7,.16),UI.gold)
	box.WorldPivot=C()
	box.Parent=scene
	return box
end

local function reveal(record,dice)
	local audio = require(script.Parent.AudioFeedback)
	audio.play("Roll")
	if ctx.busy then return end
	ctx.setAim(false)
	ctx.busy = true
	local shade = UI.new(ctx.root,"TextButton",{
		Name="Reward",Text="",Size=UDim2.fromScale(1,1),ZIndex=40,Modal=true,
		BackgroundColor3=UI.deep,BackgroundTransparency=.35,AutoButtonColor=false,
	})
	local card = UI.box(shade,"Card",D(566,287),U(.5,0,.5,0),UI.ink,Vector2.new(.5,.5))
	UI.new(card,"UIScale",{Scale=math.min(1.12,(ctx.root.AbsoluteSize.X-16)/566/ctx.root.UIScale.Scale,
		(ctx.root.AbsoluteSize.Y-16)/287/ctx.root.UIScale.Scale)})
	local view = UI.new(card,"ViewportFrame",{Size=D(249,257),Position=D(15,15),
		BackgroundColor3=UI.teal,Ambient=Color3.fromRGB(203,205,212),LightDirection=V(-.4,-1,-.7)})
	UI.round(view)
	local scene = Instance.new("WorldModel",view)
	local camera = UI.new(view,"Camera",{CFrame=CFrame.lookAt(V(0,.75,11),Vector3.zero),FieldOfView=35})
	view.CurrentCamera = camera
	local box = crate(scene)
	local model = RS.AnimalVisuals[record.speciesId]:Clone()
	Stats.decorate(model,record)
	local size = model.Hitbox.Size
	model:ScaleTo(model:GetScale()*4.4/math.max(size.X,size.Y,size.Z))
	local cubes = {}
	for i,n in dice do cubes[i] = diceModel(scene,n) end
	local rarity = UI.rarity[record.rarity]
	UI.label(card,"Title",S.Reveal,D(230,21),D(286,17),14,UI.gold,true)
	local title = UI.label(card,"Species",S.Rolling,D(265,42),D(285,42),20,UI.cream,true)
	local details = UI.new(card,"Frame",{Name="Details",Size=D(270,147),Position=D(286,82),BackgroundTransparency=1,Visible=false})
	UI.label(details,"Rarity",S.Rarities[record.rarity],D(250,23),D(0,0),17,rarity,true)
	UI.label(details,"Traits",string.format(S.Traits,S.Size[record.sizeId],S.Mutation[record.mutationId]),D(262,24),D(0,26),15,nil,true)
	UI.label(details,"Money",string.format(S.PerSecond,Stats.income(record)),D(260,36),D(0,56),27,UI.mint,true)
	UI.label(details,"Luck",string.format(S.Luck,record.luck),D(258,22),D(0,94),15,UI.gold,true)
	UI.label(details,"Odds",string.format(S.Chance,record.conditionalChance*100),D(268,23),D(0,116),13,UI.muted,true)
	local reduced = game:GetService("GuiService").ReducedMotionEnabled or ctx.profile.settings.ReducedMotion
	local elapsed,opened,connection = reduced and 1.5 or 0,false,nil
	local function close()
		if connection then connection:Disconnect() end
		if not model.Parent then model:Destroy() end
		shade:Destroy()
		ctx.busy=false
	end
	local skip = UI.button(card,"Skip",S.Skip,D(263,41),D(285,231),UI.gold,function()
		if opened then close() else elapsed=1.45 end
	end)
	connection=RunService.RenderStepped:Connect(function(dt)
		elapsed+=dt
		if elapsed>5.5 or not ctx.player.Character then
			close()
			return
		end
		for i,cube in cubes do
			local angle=math.max(0,1-elapsed)*9
			cube:PivotTo(C((i-(#cubes+1)/2)*.98,2.23+.15*math.sin(angle+i),0)*CFrame.Angles(angle,angle,0))
		end
		if elapsed<1.2 then
			box:PivotTo(C(0,-.4,0)*CFrame.Angles(0,.18,.08*math.sin(elapsed*29)))
			return
		end
		if not opened then
			opened=true
			audio.play(if record.rarity >= 4 then "Rare" else "Reveal")
			model.Parent=scene
			title.Text=S.Species[record.speciesId]
			title.TextSize=29
			details.Visible=true
			skip.Text=S.Close
		end
		local t=math.min(1,(elapsed-1.2)*4)
		box:PivotTo(C(0,-.4-6*t,0)*CFrame.Angles(-t,0,.3*t))
		model:PivotTo(C(0,-2.5-3*(1-t),0)*CFrame.Angles(0,if reduced then .65 else .65+.32*math.sin(elapsed*1.6),0))
	end)
end
ctx.reveal = function(record, dice)
	local ok,reason = pcall(reveal, record, dice)
	if not ok then
		local reward = ctx.root:FindFirstChild("Reward")
		if reward then reward:Destroy() end
		ctx.busy = false
		ctx.notify(string.format(S.Reason.Caught, S.Species[record.speciesId]),UI.mint)
		warn(reason)
	end
end
return true
