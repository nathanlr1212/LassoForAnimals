-- Representação local dos assets do Blender. Não requer upload nem IDs de animações.
-- O FBX preserva chanfros e pesos. Aqui, peças rígidas seguem os pivôs da mesma cena.
local storage = game:GetService("ServerStorage")
local data = script.Parent.FarmData
local folders = {
	animals = storage.AnimalModels,
	lassos = storage.LassoModels,
	training = storage.TrainingModels,
}
local V, C = Vector3.new, CFrame.new
local marker = "LassoForAnimals.FarmLibrary"
local Library = {}

local function piece(parent, name, size, cf, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.Material = Enum.Material.SmoothPlastic
	if color then
		part.Color = Color3.fromHex(color)
	else
		part.Transparency = 1
		part.CastShadow = false
	end
	part.Parent = parent
	return part
end

local function attach(part, name, offset)
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = offset
	point.Parent = part
end

local function weld(anchor, part)
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = anchor
	weldConstraint.Part1 = part
	weldConstraint.Parent = part
end

local function rig(model, definition, isTool)
	local nodes = {}
	for _, joint in definition.Joints do
		local name, parent, position = table.unpack(joint)
		local part = piece(model, name, V(.1, .1, .1), C(position))
		nodes[name] = part
		if name == "Root" then
			part.Anchored = not isTool
			part.Massless = false
			if isTool then
				part.Name = "Handle"
				part.CFrame = C(0, .44, 0)
				part.Size = V(.28, .8, .28)
			end
		else
			local jointPart = nodes[parent]
			local motor = Instance.new("Motor6D")
			motor.Name = name .. "Joint"
			motor.Part0 = jointPart
			motor.Part1 = part
			motor.C0 = jointPart.CFrame:ToObjectSpace(part.CFrame)
			motor.Parent = jointPart
		end
	end
	return nodes
end

function Library.create(name)
	local definition = require(data:FindFirstChild(name))
	local isTool = definition.Category == "lassos"
	local model = Instance.new(isTool and "Tool" or "Model")
	model.Name = name
	model:SetAttribute("Generator", marker)
	model:SetAttribute("LocalPreview", true)
	local nodes = rig(model, definition, isTool)
	local root = nodes.Root
	local visuals = Instance.new("Model")
	visuals.Name = "Geometry"
	visuals.Parent = model
	for index, row in definition.Parts do
		local joint = nodes[row[1]]
		local block = piece(visuals, row[1] .. index, V(row[4], row[5], row[6]),
			C(table.unpack(row, 7, 18)), row[2])
		if row[3] then block.Shape = Enum.PartType.Cylinder end
		weld(joint, block)
	end
	if isTool then
		model.RequiresHandle = true
		model.CanBeDropped = false
		attach(root, "RopeOrigin", V(0, .45, 0))
		attach(root, "LoopAttachment", V(.42, 1.52, .068))
		return model
	end
	model.PrimaryPart = root
	if definition.Category == "animals" then
		model:SetAttribute("SpeciesId", name)
		local center, size = visuals:GetBoundingBox()
		local hitbox = piece(model, "Hitbox", size, center)
		hitbox.CanQuery = true
		weld(root, hitbox)
		attach(root, "CaptureAttachment", nodes.Body.Position)
		local controller = Instance.new("AnimationController")
		controller.Parent = model
		Instance.new("Animator").Parent = controller
	else
		attach(root, "TrainingTarget", V(0, 3.065, .86))
	end
	return model
end

-- Uma importação manual tem prioridade. Nunca remover um modelo do criador.
function Library.install()
	for _, module in data:GetChildren() do
		if not module:IsA("ModuleScript") then continue end
		local target = folders[require(module).Category]
		local old = target:FindFirstChild(module.Name)
		if not old or old:GetAttribute("Generator") == marker then
			local replacement = Library.create(module.Name)
			if old then old:Destroy() end
			replacement.Parent = target
		end
	end
end

function Library.placeDummy(station, facing)
	local template = storage.TrainingModels:FindFirstChild("WoodDummy")
	local dummy = if template then template:Clone() else Library.create("WoodDummy")
	local position = station.Dummy.WorldPosition
	dummy:PivotTo(CFrame.lookAt(position, position - facing))
	dummy.Parent = station
end

return table.freeze(Library)
