-- Peças estruturais, placas e instanciamento dos blocos exportados pelo Blender.
local data = require(script.Parent.EnvironmentData)
local map = require(game:GetService("ReplicatedStorage").Configs.Map)
local Build = {}

function Build.group(parent, name, class)
	local group = Instance.new(class or "Model")
	group.Name = name
	group.Parent = parent
	return group
end

function Build.part(parent, name, size, frame, color, material, solid, class)
	local p = Instance.new(class or "Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = frame
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = color
	p.CanCollide = solid == true
	p.CanTouch = false
	p.CanQuery = p.CanCollide
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A frente local das peças exportadas aponta para +Z. Escala uniforme em studs.
function Build.asset(parent, name, pivot, scale, solid, palette)
	local model = Build.group(parent, name)
	for _, row in data[name] do
		local size = Vector3.new(row[3], row[4], row[5]) * scale
		local offset = CFrame.new(row[6] * scale, row[7] * scale, row[8] * scale, table.unpack(row, 9, 17))
		local color = (palette and palette[row[2]]) or data.Colors[row[2]]
		Build.part(model, row[1], size, pivot * offset, color, nil, solid)
	end
	model.WorldPivot = pivot
	return model
end

function Build.lettering(part, text, face, ink)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Lettering"
	surface.Face = face or Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 28
	surface.LightInfluence = 0.12
	surface.MaxDistance = 480
	surface.Parent = part
	local label = Instance.new("TextLabel")
	label.Name = "Caption"
	label.AnchorPoint = Vector2.new(.5, .5)
	label.Position = UDim2.fromScale(.5, .5)
	label.Size = UDim2.fromScale(.91, .85)
	label.TextScaled = true
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = ink or data.Colors.Cream
	label.Text = text
	label.Parent = surface
	return label
end

function Build.sign(parent, name, position, direction, width, height, text, trim, floorY)
	local frame = CFrame.lookAt(position, position + direction)
	local sign = Build.group(parent, name)
	local postHeight = position.Y - (floorY or map.Hill.Top)
	for _, side in { -1, 1 } do
		Build.part(sign, "Post", Vector3.new(.8, postHeight, .8),
			frame * CFrame.new(side * width * .37, -postHeight / 2, .4), data.Colors.Bark, Enum.Material.Wood, true)
	end
	Build.part(sign, "Frame", Vector3.new(width + .55, height + .55, .7), frame, trim or data.Colors.Honey)
	local board = Build.part(sign, "Board", Vector3.new(width, height, .25), frame * CFrame.new(0, 0, -.4), data.Colors.Roof)
	Build.lettering(board, text)
	return sign
end

return Build
