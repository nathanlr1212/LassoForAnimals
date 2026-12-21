local RS = game:GetService("ReplicatedStorage")
local S = require(RS.Shared.Strings)
local stats = require(RS.Shared.AnimalStats)
local B = require(script.Parent.Construction)
local levels = require(RS.Configs.Training).Levels
local plots = {}
local function base(n)
	return workspace.GeneratedMap.LassoWorld.Plots[string.format("Plot%02d", n)]
end
function plots.assign(session)
	for n = 1, 6 do
		local plot = base(n)
		if not plot:GetAttribute("Owner") then
			plot:SetAttribute("Owner", session.player.UserId)
			plot.OwnerSign.Board.Lettering.Caption.Text = string.format(S.Owned, n, session.player.DisplayName)
			session.plot = plot
			local reference = Instance.new("ObjectValue")
			reference.Name = tostring(session.player.UserId)
			reference.Value = plot
			reference.Parent = workspace.PlayerPlots
			session.plotLink = reference
			return true
		end
	end
	return false
end

local function expand(plot,capacity)
	local side = math.sign(plot.Lot.Position.X)
	local z = plot.Lot.Position.Z
	for i=9,capacity do
		if plot.Slots:FindFirstChild("Slot"..i) then continue end
		local k = i-9
		local x = (122 + k%4*6)*side
		local y = 60.23 + math.floor(k/8)*6.6
		local pos = Vector3.new(x,y,z-18.5+math.floor(k%8/4)*7)
		local shelf = B.part(plot.Slots,"Slot"..i,Vector3.new(5.8,.35,6.5),CFrame.new(pos),
			Color3.fromHex("aa6937"),Enum.Material.Wood,false)
		shelf:SetAttribute("Slot",i)
		local pivot = Instance.new("Attachment")
		pivot.Name = "Display"
		pivot.Position = Vector3.new(0,.175,0)
		pivot.Parent = shelf
		if k>=8 then
			B.part(shelf,"Support",Vector3.new(.3,6.6,.3),CFrame.new(pos+Vector3.new(2.5,-3.3,2.9)),
				Color3.fromHex("714228"),Enum.Material.Wood,false)
		end
	end
end

local function replaceDummy(plot,level)
	local station = plot.TrainingStation
	local old = station:FindFirstChildWhichIsA("Model")
	if (old:GetAttribute("Level") or 1) == level then return end
	local dummy = game.ServerStorage.TrainingModels[levels[level].model]:Clone()
	dummy:SetAttribute("Level",level)
	dummy:PivotTo(old:GetPivot())
	old:Destroy()
	dummy.Parent = station
end

function plots.refresh(session)
	local plot,p = session.plot,session.profile
	if not plot then return end
	replaceDummy(plot,p.trainingLevel)
	expand(plot,p.plotCapacity)
	local assigned = {}
	for _,a in p.animals do
		if a.slot then assigned[a.slot] = a end
	end
	for _,pad in plot.Slots:GetChildren() do
		local index = pad:GetAttribute("Slot")
		local record = assigned[index]
		local old = pad:FindFirstChild("Resident")
		if old and record and old:GetAttribute("RecordId") == record.id then continue end
		if old then old:Destroy() end
		if not record then continue end
		local model = game.ServerStorage.AnimalModels[record.speciesId]:Clone()
		model.Name = "Resident"
		model:SetAttribute("RecordId",record.id)
		model.Hitbox.CanQuery = false
		stats.decorate(model,record)
		if index>8 then model:ScaleTo(math.min(model:GetScale(), .72)) end
		local point = pad.Display.WorldPosition
		local direction = if index>8 then Vector3.zAxis else Vector3.zAxis*math.sign(plot.Lot.Position.Z-point.Z)
		model:PivotTo(CFrame.lookAt(point,point-direction))
		local label = Instance.new("BillboardGui")
		label.Adornee = model.Root
		label.Size = UDim2.fromOffset(136,42)
		label.StudsOffsetWorldSpace = Vector3.yAxis*(model.Hitbox.Size.Y+1.4)
		label.MaxDistance = if index>8 then 24 else 65
		label.Parent = model
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1,1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.GothamBold
		text.TextSize = 15
		text.TextColor3 = Color3.fromHex("ffefb2")
		text.TextStrokeTransparency = .15
		text.Text = S.Species[record.speciesId].."\n"..string.format(S.PerSecond,stats.income(record))
		text.Parent = label
		model.Parent = pad
	end
end

function plots.release(session)
	local plot = session.plot
	if plot and plot:GetAttribute("Owner") == session.player.UserId then
		for _,pad in plot.Slots:GetChildren() do
			if pad:GetAttribute("Slot") > 8 then pad:Destroy()
			elseif pad:FindFirstChild("Resident") then pad.Resident:Destroy() end
		end
		replaceDummy(plot,1)
		plot:SetAttribute("Owner", nil)
		plot.OwnerSign.Board.Lettering.Caption.Text = string.format(S.Owner, plot:GetAttribute("PlotId"))
		session.plotLink:Destroy()
	end
	session.plot = nil
end
return plots
