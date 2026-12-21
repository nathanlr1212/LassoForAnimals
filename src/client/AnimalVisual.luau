local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local trajectory = require(RS.Shared.Trajectory)
local distant = require(script.Parent:WaitForChild("DistantView"))
local ctx = require(script.Parent.GameContext)
local visual = { items = {} }
local library = RS:WaitForChild("AnimalVisuals")
local active = workspace:WaitForChild("ActiveAnimals")
local folder = Instance.new("Folder")
folder.Name = "LocalHerd"
folder.Parent = workspace

local function watch(source)
	if visual.items[source.Name] or not source:GetAttribute("SpeciesId") then return end
	local animal = library:WaitForChild(source:GetAttribute("SpeciesId")):Clone()
	if not source.Parent or visual.items[source.Name] then
		animal:Destroy()
		return
	end
	local scale = source:GetAttribute("Scale")
	animal:ScaleTo(scale)
	local motors = {}
	for _, joint in animal:GetDescendants() do
		if joint:IsA("Motor6D") then motors[joint.Part1.Name] = joint end
	end
	local shadow = Instance.new("Part")
	shadow.Name = "Shadow"
	shadow.Shape = Enum.PartType.Cylinder
	shadow.Transparency = .72
	shadow.Color = Color3.fromRGB(62, 38, 27)
	shadow.Size = Vector3.new(.035, animal.Hitbox.Size.Z * .84, animal.Hitbox.Size.X)
	shadow.Anchored = true
	shadow.CanCollide = false
	shadow.CanTouch = false
	shadow.CanQuery = false
	shadow.CastShadow = false
	shadow.Parent = folder
	local item = {
		model = animal, source = source, shadow = shadow, motors = motors,
		scale = scale, factor = 1, footprint = shadow.Size, last = 0,
		start = source:GetAttribute("Start"), speed = source:GetAttribute("Speed"),
		z = source:GetAttribute("LaneZ"), offset = source:GetAttribute("Offset"),
	}
	visual.items[source.Name] = item
	item.frame = trajectory.at(item.start, item.speed, item.z, workspace:GetServerTimeNow())
	animal:PivotTo(item.frame)
	animal.Parent = folder
end

local function forget(source)
	local item = visual.items[source.Name]
	if not item then return end
	item.model:Destroy()
	item.shadow:Destroy()
	visual.items[source.Name] = nil
end

local function move(item, now)
	local frame = trajectory.at(item.start, item.speed, item.z, now)
	item.frame = frame
	local eye = workspace.CurrentCamera.CFrame.Position
	local point,factor = distant.project(frame.Position,eye)
	if factor~=item.factor then
		item.model:ScaleTo(item.scale*factor)
		item.shadow.Size = item.footprint*factor
		item.factor = factor
	end
	local render = CFrame.new(point)*frame.Rotation
	item.model.Root.CFrame = render
	item.shadow.CFrame = render * CFrame.new(0, .072*factor, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local lite = ctx.profile and ctx.profile.settings.LowGraphics
	item.shadow.Transparency = lite and 1 or .72
	if (item.z>620 or lite) and now-item.last<(lite and .15 or 1/12) then return end
	item.last=now
	local phase = (now - item.start) * math.abs(item.speed) * 1.42
	local wave = math.sin(phase)
	for name, joint in item.motors do
		if name == "Body" then
			joint.Transform = CFrame.new(0, .10 * factor * math.abs(wave), 0)
		elseif name == "Head" then
			joint.Transform = CFrame.Angles(.07 * math.sin(2 * phase), 0, 0)
		elseif name == "Tail" then
			joint.Transform = CFrame.Angles(0, wave * .32, 0)
		elseif name:sub(1, 4) == "Wing" then
			joint.Transform = CFrame.Angles(0, 0, .13 * wave)
		else
			local diagonal = if name == "ForeL" or name == "HindR" then 1 else -1
			joint.Transform = CFrame.new(0, .16 * factor * math.max(0, diagonal * math.cos(phase)), 0)
				* CFrame.Angles(.4 * wave * diagonal, 0, 0)
		end
	end
end

active.ChildAdded:Connect(watch)
active.ChildRemoved:Connect(forget)
for _, model in active:GetChildren() do watch(model) end
RunService.PreSimulation:Connect(function()
	local now = workspace:GetServerTimeNow()
	for _, item in visual.items do
		if not ctx.aiming and item.z>620 and now-item.last<.18 then continue end
		move(item, now)
	end
end)
return visual
