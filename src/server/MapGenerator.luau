-- Chamável na Command Bar em Edit e no servidor. Sem dependências de rede.
local buildHill = require(script.Parent.Hill)
local buildValley = require(script.Parent.Valley)
local owner = "LassoForAnimals.MapGenerator"
local rootName = "LassoWorld"

local function generate(container)
	container = container or workspace:WaitForChild("GeneratedMap")
	local previous = container:FindFirstChild(rootName)
	assert(not previous or previous:GetAttribute("Generator") == owner,
		"LassoWorld já existe e não pertence ao gerador. Geração interrompida.")
	local world = Instance.new("Folder")
	world.Name = rootName
	world:SetAttribute("Generator", owner)
	-- Montagem fora da árvore. Uma falha não remove a última versão funcional.
	local ok, reason = pcall(function()
		buildHill(world)
		buildValley(world)
	end)
	if not ok then
		world:Destroy()
		error(reason, 2)
	end
	if previous then
		previous:Destroy()
	end
	world.Parent = container
	return world
end

return table.freeze({ generate = generate })
