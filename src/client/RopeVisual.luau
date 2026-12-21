local RunService = game:GetService("RunService")
local function flight(tool, player, target, start)
	local h = tool:FindFirstChild("Handle")
	local origin = h and h:FindFirstChild("RopeOrigin")
	if not origin then return end
	local folder = Instance.new("Folder")
	folder.Name = "RopeFX"
	folder.Parent = workspace
	local points = {}
	local function point()
		local p = Instance.new("Part")
		p.Anchored = true
		p.Transparency = 1
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.Size = Vector3.one * .1
		p.Parent = folder
		return Instance.new("Attachment", p)
	end
	local function link(a, b)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a, b
		beam.Width0, beam.Width1 = .13, .13
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 189, 80))
		beam.FaceCamera = true
		beam.LightEmission = .18
		beam.Parent = folder
	end
	for i = 1, 20 do
		points[i] = point()
		if i > 1 then link(points[i-1], points[i]) end
	end
	link(points[20], points[1])
	local mid = point()
	link(origin, mid)
	link(mid, points[1])
	local elapsed = 0
	local connection
	connection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or tool.Parent ~= player.Character or elapsed > (target and .72 or 8) or (start and not start()) then
			connection:Disconnect()
			folder:Destroy()
			return
		end
		local from = origin.WorldPosition
		local turn = elapsed * 11
		local center = root.Position + Vector3.new(math.sin(turn)*1.4, 3.6, math.cos(turn)*1.4)
		local radius = 2
		local lift = 0
		if target then
			local t = if elapsed <= .36 then elapsed / .36 else 1 - (elapsed - .36) / .36
			lift = math.sin(math.pi*t) * math.min((target-from).Magnitude * .18, 24)
			center = from:Lerp(target, t) + Vector3.yAxis * lift
			radius = if elapsed < .36 then 1.5 + t * 2 else math.max(.12, 3.5 - (elapsed-.36)*24)
		end
		mid.Parent.Position = (from+center)*.5 + Vector3.yAxis * (lift*.45)
		for i, attachment in points do
			local a = (i-1)*math.pi/10 + turn
			attachment.Parent.Position = center + Vector3.new(math.sin(a), .12 * math.sin(2*a), math.cos(a)) * radius
		end
	end)
end
return flight
