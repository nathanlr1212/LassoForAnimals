-- Representação local da paisagem distante. A escala é uniforme em torno do olho,
-- portanto cada vértice permanece no mesmo raio. Nenhuma peça participa da física.
local RunService = game:GetService("RunService")
local regions = require(game.ReplicatedStorage.Configs.Biomes)
local ctx = require(script.Parent.GameContext)
local distanceScale = .31
local firstRegion = 4
local startZ = regions[firstRegion].StartZ
local view = {}
local saved = {}
local proxy, lastEye

function view.project(point, eye)
	if point.Z < startZ or not ctx.aiming then return point, 1 end
	return eye:Lerp(point,distanceScale), distanceScale
end

local function clear()
	if proxy then proxy:Destroy() end
	proxy, lastEye = nil, nil
	for part, alpha in saved do
		if part.Parent then part.LocalTransparencyModifier = alpha end
	end
	table.clear(saved)
end

local function build()
	local world = workspace.GeneratedMap:FindFirstChild("LassoWorld")
	local road = world and world:FindFirstChild("Road")
	local scenery = world and world:FindFirstChild("Scenery")
	if not road or not scenery then return end
	-- Esperar o conjunto persistente evita montar meia região com streaming ativo.
	local sources = {}
	for i=2,#regions do
		local id = regions[i].Id
		local floor = road:FindFirstChild(id)
		local bank = scenery:FindFirstChild(id)
		local decor = bank and bank:FindFirstChild("Landmarks")
		if not floor or not decor then return end
		if i>=firstRegion then
			table.insert(sources,floor)
			for _,p in floor:GetDescendants() do if p:IsA("BasePart") then table.insert(sources,p) end end
		end
		for _,p in decor:GetDescendants() do if p:IsA("BasePart") then table.insert(sources,p) end end
	end
	proxy = Instance.new("Model")
	proxy.Name = "DistantView"
	local function surface(p,center,size,rotation)
		local piece = Instance.new("Part")
		piece.Name = p.Name
		piece.Anchored = true
		piece.CanCollide, piece.CanTouch, piece.CanQuery = false,false,false
		piece.CastShadow = false
		piece.Material, piece.Color = p.Material, p.Color
		piece.Size = size*distanceScale
		piece.CFrame = CFrame.new(center*distanceScale)*rotation
		piece.Parent = proxy
		return piece
	end
	for _,p in sources do
		local center,size = p.Position,p.Size
		if p.Parent==road or p.Name=="Meadow" then
			-- Somente a superfície, sem a espessura que ocultaria a transição anterior.
			center += Vector3.yAxis*(size.Y/2-.05)
			size = Vector3.new(size.X,.1,size.Z)
		end
		if p.Name=="Rim" then
			-- Encostas em degraus deixam as silhuetas da margem anterior à vista.
			local side = math.sign(center.X)
			local index = p.Parent:GetAttribute("Index")
			for i=1,4 do
				local h = 13 + (index*13+i*9+side*3)%25
				local z = center.Z+(i-2.5)*size.Z/4
				local point = Vector3.new(side*213,h/2,z)
				local rot = CFrame.Angles(0,.06*side,-.12*side)
				surface(p,point,Vector3.new(36,h,78),rot)
				local cap = surface(p,point+Vector3.yAxis*(h/2),Vector3.new(37,3,79),rot)
				cap.Color = regions[index].Bank
			end
		else
			surface(p,center,size,p.CFrame.Rotation)
		end
		saved[p] = p.LocalTransparencyModifier
		p.LocalTransparencyModifier = 1
	end
	proxy.WorldPivot = CFrame.identity
	proxy.Parent = workspace
end

ctx.mode.Event:Connect(function()
	if not ctx.aiming then clear() end
end)
RunService:BindToRenderStep("DistantView",Enum.RenderPriority.Camera.Value+3,function()
	if not ctx.aiming then return end
	if not proxy then build() end
	if not proxy then return end
	local eye = workspace.CurrentCamera.CFrame.Position
	if lastEye and (lastEye-eye).Magnitude<.01 then return end
	lastEye = eye
	proxy:PivotTo(CFrame.new(eye*(1-distanceScale)))
end)
return view
