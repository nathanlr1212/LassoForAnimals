--!strict
-- CanQuery sozinho não exclui uma parede com CanCollide ligado.
-- Usar o mesmo filtro na mira local e na futura validação no servidor.
local function sightParams(world: Instance, character: Model?): RaycastParams
	local exclude: {Instance} = { world:WaitForChild("Barriers") }
	if character then
		table.insert(exclude, character)
	end
	local params = RaycastParams.new()
	params.ExcludeInstances = exclude
	return params
end

return table.freeze({ sightParams = sightParams })
