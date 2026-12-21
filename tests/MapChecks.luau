-- Teste de integração no servidor durante Play. Não movimenta nem altera o avatar.
return function()
	local world = workspace.GeneratedMap.LassoWorld
	local mapQuery = require(game:GetService("ReplicatedStorage").Shared.MapQuery)
	local V = Vector3.new
	local counts = { paths = 0, rays = 0, barriers = 0 }
	local overlap = OverlapParams.new()
	overlap.IncludeInstances = { world }
	overlap.RespectCanCollide = true
	local ground = RaycastParams.new()
	ground.IncludeInstances = { world }

	local function walkable(x, z, width, depth)
		local center = V(x, 63.5, z)
		local hits = workspace:GetPartBoundsInBox(CFrame.new(center), V(width, 5, depth), overlap)
		if #hits > 0 then
			error("Passagem bloqueada em " .. tostring(center) .. " por " .. hits[1]:GetFullName())
		end
		for _, factor in { -.49, 0, .49 } do
			local origin = center + V(width * factor, 0, depth * factor)
			local floor = workspace:Raycast(origin, V(0, -5, 0), ground)
			assert(floor and math.abs(floor.Position.Y - 60) < .5, "Piso ausente em " .. tostring(origin))
		end
		counts.paths += 1
	end
	walkable(0, -120, 49.9, 238)
	walkable(0, -10, 199, 19)
	for _, side in { -1, 1 } do
		for _, z in { -65, -130, -195 } do
			walkable(68 * side, z, 136, 9)
		end
	end
	for _, shop in world.Shops:GetChildren() do
		local base = shop.Base.Position
		walkable(23 * math.sign(base.X), base.Z, 6, 8)
	end

	-- O raio de controle precisa atingir a parede antes de aplicar o filtro de mira.
	for _, wall in world.Barriers:GetChildren() do
		assert(wall.Transparency == 1 and wall.CanCollide and wall.Anchored)
		counts.barriers += 1
	end
	assert(counts.barriers == 4)
	local eye = V(0, 65, -1)
	local raw = workspace:Raycast(eye, V(0, 0, 10), ground)
	assert(raw and raw.Instance == world.Barriers.Front, "Barreira frontal ausente")
	local params = mapQuery.sightParams(world)
	-- Ignora os avatares apenas neste teste de geometria estática.
	params.IncludeInstances = { world }
	for _, originX in { -75, 0, 75 } do
		local origin = eye + V(originX, 0, 0)
		for i = 0, 7 do
			for _, x in { -75, 0, 75 } do
				for _, dz in { .1, 150, 299.9 } do
					local target = V(x, 2, 20 + i * 300 + dz)
					local hit = workspace:Raycast(origin, target - origin, params)
					if hit then error("Visão bloqueada por " .. hit.Instance:GetFullName()) end
					counts.rays += 1
				end
			end
		end
	end
	return counts
end
