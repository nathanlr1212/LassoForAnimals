local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UI = require(script.Parent.UI)
local ctx = require(script.Parent.GameContext)
local distant = require(script.Parent:WaitForChild("DistantView"))
local Range = require(RS.Shared.Range)
local cfg = require(RS.Configs.Training)
local fx = require(script.Parent.RopeVisual)
local S = ctx.strings
local U, D = UDim2.new, UDim2.fromOffset

local limit = Instance.new("Part")
limit.Name = "RangeLimit"
limit.Anchored = true
limit.Size = Vector3.new(160,.2,1.35)
limit.Color = Color3.fromRGB(248, 53, 63)
limit.Material = Enum.Material.Neon
limit.CanCollide, limit.CanTouch, limit.CanQuery = false,false,false
limit.CastShadow = false
limit.Parent = workspace

-- Duas pontas fixas no limite, com largura visual mínima mesmo na última região.
local truePosition = limit.Position
local beam = Instance.new("Beam")
for i,sign in {-1,1} do
	local edge = Instance.new("Attachment")
	edge.Position = Vector3.new(sign*limit.Size.X/2,0,0)
	edge.Parent = limit
	if i==1 then beam.Attachment0=edge else beam.Attachment1=edge end
end
beam.Color = ColorSequence.new(limit.Color)
beam.Transparency = NumberSequence.new(.06)
beam.LightEmission = .1
beam.LightInfluence = 0
beam.FaceCamera = true
beam.Enabled = false
beam.Parent = limit
RunService:BindToRenderStep("RangeLimit",Enum.RenderPriority.Camera.Value+3,function()
	local cam = workspace.CurrentCamera
	beam.Enabled = ctx.aiming and ctx.profile~=nil and cam~=nil
	if not beam.Enabled then
		if limit.Position~=truePosition then limit.Position=truePosition end
		return
	end
	local projected,scale = distant.project(truePosition,cam.CFrame.Position)
	limit.Position = projected
	local halfWidth = 80*scale
	beam.Attachment0.Position = Vector3.new(-halfWidth,0,0)
	beam.Attachment1.Position = Vector3.new(halfWidth,0,0)
	local depth = math.max(.1,cam:WorldToViewportPoint(limit.Position).Z)
	local studPerPixel = 2*depth*math.tan(math.rad(cam.FieldOfView/2))/math.max(1,cam.ViewportSize.Y)
	local width = math.max(.14,studPerPixel*4)
	beam.Width0,beam.Width1 = width,width
end)

local panel = UI.box(ctx.root, "Range", D(238,75), U(1,-252,0,12))
local number = UI.label(panel,"Value","",D(216,26),D(11,6),18,UI.gold,true)
local nextText = UI.label(panel,"Next","",D(216,22),D(11,32),14,UI.muted,true)
local track = UI.round(UI.new(panel,"Frame",{Position=D(11,59),Size=D(216,6),BackgroundColor3=UI.deep}),4)
local bar = UI.round(UI.new(track,"Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=UI.mint}),4)
local station
local button = UI.button(ctx.root,"Train",S.Training,D(220,46),U(.5,-110,1,-107),UI.mint,function()
	if station and ctx.equip() then
		ctx.remotes.TrainRequest:FireServer()
	end
end)
local hint = UI.label(ctx.root,"TrainingHint","",D(320,28),U(.5,-160,1,-141),15)
hint.TextStrokeTransparency = .22
local function refresh(p)
	local id, threshold, ratio = Range.progress(p.range)
	truePosition = Vector3.new(0,.16,Range.toZ(p.range))
	limit.Position = truePosition
	number.Text = string.format(S.Range,p.range)
	nextText.Text = if ratio == 1 then S.Max else string.format(S.Next,S.Biomes[id],threshold)
	bar.Size = UDim2.fromScale(ratio,1)
	button.Text = string.format(S.Train,cfg.Levels[p.trainingLevel].gain)
	local upgrade = cfg.Levels[p.trainingLevel+1]
	hint.Text = if upgrade then string.format(S.UpgradePrice,upgrade.cost) else S.Max
end
ctx.changed.Event:Connect(refresh)
if ctx.profile then refresh(ctx.profile) end
ctx.remotes:WaitForChild("TrainResult").OnClientEvent:Connect(function(ok, reason, amount)
	if ok then
		if station and ctx.tool() then fx(ctx.tool(),ctx.player,station.WorldPosition) end
		ctx.notify(string.format(S.Gain,amount),UI.mint)
	else
		ctx.notify(S.Reason[reason],UI.red)
	end
end)
RunService.Heartbeat:Connect(function()
	local root = ctx.player.Character and ctx.player.Character:FindFirstChild("HumanoidRootPart")
	local world = workspace.GeneratedMap:FindFirstChild("LassoWorld")
	local plots = world and world:FindFirstChild("Plots")
	local plot = plots and ctx.plotId and plots:FindFirstChild(string.format("Plot%02d",ctx.plotId))
	local pad = plot and plot:FindFirstChild("TrainingStation")
	local target = pad and pad:FindFirstChild("TrainingTarget",true)
	station = nil
	if target and root and (target.WorldPosition - root.Position).Magnitude < cfg.Distance then station = target end
	ctx.nearAction = station ~= nil
	button.Visible = station ~= nil and not ctx.busy
	hint.Visible = button.Visible
	panel.Visible = not ctx.busy and (not ctx.aiming or ctx.root.AbsoluteSize.X > 630)
	limit.Transparency = ctx.profile and not ctx.aiming and .08 or 1
end)
return true
