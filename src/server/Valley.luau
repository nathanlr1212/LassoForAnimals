local replicated = game:GetService("ReplicatedStorage")
local cfg = require(replicated.Configs.Map)
local regions = require(replicated.Configs.Biomes)
local strings = require(replicated.Shared.Strings)
local B = require(script.Parent.Construction)
local V, C, hex = Vector3.new, CFrame.new, Color3.fromHex
local road = cfg.Road

local function farm(scenery)
	B.asset(scenery, "Barn", C(132, 0, 108) * CFrame.Angles(0, -2.34, 0), 1.6, false)
	for _, side in { -1, 1 } do
		for _, z in { 32, 85, 142, 198, 273 } do
			local x = side * (z == 85 and 99 or 108)
			B.asset(scenery, "Oak", C(x, 0, z + side * 8) * CFrame.Angles(0, z, 0), 1.1 + (z % 4) * .25, false)
		end
		for _, z in { 55, 75, 95, 152, 172, 192, 212, 232 } do
			B.asset(scenery, "Fence", C(86 * side, 0, z) * CFrame.Angles(0, math.pi / 2, 0), 1, false)
		end
		for _, z in { 49, 165, 245 } do
			local pivot = C(96 * side, 0, z) * CFrame.Angles(0, .45 * side, 0)
			B.asset(scenery, "Hay", pivot * C(0, 0, -3.1), 1.5, false)
			B.asset(scenery, "Hay", pivot * C(0, 0, 3.1), 1.5, false)
			B.asset(scenery, "Hay", pivot * C(0, 5.25, 0), 1.5, false)
		end
	end
	-- Lavoura e fileiras de palha em frente ao celeiro, sempre fora da faixa de cruzamento.
	for row = 0, 6 do
		B.part(scenery, "Wheat", V(5, 3, 97), C(-129 - row * 7, 1.5, 122),
			row % 2 == 0 and hex("f1a934") or hex("ffcc41"), Enum.Material.Grass)
	end
end

-- Cada região mantém uma silhueta por margem quando o streaming remove os detalhes.
local themes = {
	Desert = {"Cactus",2.25}, Haunted = {"Pumpkin",2.7}, Robotic = {"Dynamo",2.15},
	Jungle = {"Ruin",1.82}, Sakura = {"Cherry",1.83}, Ocean = {"Coral",2.4}, Snow = {"Fir",2.3},
}

local function decorate(sides,region)
	local name, scale = table.unpack(themes[region.Id])
	local markers = B.group(sides,"Landmarks")
	markers.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	for _,side in {-1,1} do
		local function place(parent,x,z,size,angle)
			local pivot = C(side*x,0,region.StartZ+z) * CFrame.Angles(0,math.pi+side*angle,0)
			local model = B.asset(parent,name,pivot,scale*size,false)
			for _,piece in model:GetChildren() do
				if piece.Name=="Light" or piece.Name:match("^Light%.") or piece.Name=="Core" and name=="Dynamo"
					or piece.Name=="Halo" or piece.Name=="Gem" then
					piece.Material = Enum.Material.Neon
				end
				piece.CastShadow = size>=.8
			end
		end
		place(markers,119,145+side*65,1,.46)
		place(sides,104,146-side*67,.64,.72)
		place(sides,138,149-side*27,.48,.12)
		place(sides,102,262+side*8,.55,.35)
		if region.Id=="Desert" then
			for i=1,3 do
				B.part(sides,"Dune",V(36,15,59),C(side*147,3,region.StartZ+85*i)*CFrame.Angles(.26,.1,side*.29),
					region.Floor,Enum.Material.Sand)
			end
		elseif region.Id=="Ocean" then
			for i=1,9 do
				local z = region.StartZ+30*i
				B.part(sides,"Foam",V(4,.22,17),C(side*(91+i%3*9),.13,z)*CFrame.Angles(0,side*.18,0),hex("a1f5ff"))
			end
		elseif region.Id=="Robotic" then
			B.part(markers,"Beacon",V(1,.33,294),C(side*85,.16,region.StartZ+150),region.Accent,Enum.Material.Neon)
		end
	end
end

local function regionParts(roadModel, scenery, index, region)
	local centerZ = (region.StartZ + region.EndZ) / 2
	local half, length, y = road.HalfWidth, region.EndZ - region.StartZ, road.SurfaceY
	local segment = B.part(roadModel, region.Id, V(half * 2, 8, length),
		C(0, y - 4, centerZ), region.Floor, Enum.Material.Sand, true)
	segment:SetAttribute("Index", index)
	segment:SetAttribute("StartZ", region.StartZ)
	segment:SetAttribute("EndZ", region.EndZ)
	segment:SetAttribute("CrossingMinX", -road.CrossingX)
	segment:SetAttribute("CrossingMaxX", road.CrossingX)
	segment:SetAttribute("EntryRange", region.EntryRange)
	segment:SetAttribute("EndRange", region.EndRange)

	local sides = B.group(scenery, region.Id)
	for _, side in { -1, 1 } do
		local x = side * (half + 60)
		local surface = if region.Id=="Ocean" then Enum.Material.Glass elseif region.Id=="Snow" then Enum.Material.Snow
			elseif region.Id=="Desert" then Enum.Material.Sand else Enum.Material.Grass
		B.part(segment, "Meadow", V(120, 8, length), C(x, y - 4, centerZ), region.Bank, surface, true)
		B.part(segment, "Verge", V(3.5, .1, length), C(side * (half + 1.75), y, centerZ), region.Accent)
		B.part(segment, "Rim", V(90, 54, length), C(side * (half + 165), 19, centerZ), region.Ridge)
		for i = 1, 4 do
			local height = 24 + (index * 23 + i * 29 + side * 5) % 62
			local z = region.StartZ + (i - .5) * length / 4
			local pivot = C(side * (half + 132), -5, z) * CFrame.Angles(0, side * .17, -side * .13)
			B.part(sides, "Bluff", V(72, height + 10, 70), pivot * C(0, height / 2, 0),
				region.Ridge, Enum.Material.Rock)
			B.part(sides, "Crest", V(73, 5, 71), pivot * C(0, height + 7.5, 0), region.Bank, Enum.Material.Grass)
			local ledge = C(side * (half + 106), -3, z + 6) * CFrame.Angles(.06, -.12 * i, -side * .18)
			B.part(sides, "Ledge", V(43, height * .6, 57), ledge * C(0, height * .26, 0),
				region.Ridge:Lerp(region.Bank, .3), Enum.Material.Rock)
			B.part(sides, "LedgeGrass", V(44, 3, 58), ledge * C(0, height * .56 + 1.5, 0),
				region.Bank, Enum.Material.Grass)
		end
		for i = 1, 12 do
			local h = 1 + (index * 3 + i * 2) % 7
			B.part(sides, "Rock", V(h + 3, h, h * 1.4),
				C(side * (half + 12 + (i * 13) % 65), h * .28, region.StartZ + i * 23)
				* CFrame.Angles(.18, i, .23), region.Ridge:Lerp(region.Bank, .42), Enum.Material.Rock)
		end
	end
	local text = string.format("%02d  %s\n%s", index, strings.Biomes[region.Id], string.format(strings.Range, region.EntryRange))
	B.sign(sides, "Milestone", V(-half - 21, 12, region.StartZ + 6), V(0, 0, -1), 36, 12, text, region.Accent, y)
	if index == 1 then
		farm(sides)
		-- Marcas rasas na terra, sem colisão nem consulta. Nenhum volume cruza a linha de mira.
		local rng = Random.new(138)
		for i = 1, 56 do
			local x = (i % 2 == 0 and -1 or 1) * rng:NextNumber(4, half - 6)
			local z = rng:NextNumber(region.StartZ + 8, region.EndZ - 8)
			local tint = region.Floor:Lerp(i % 3 == 0 and hex("a45e31") or hex("ffcf83"), .32)
			B.part(sides, "Dust", V(rng:NextNumber(1.4, 4), .05, rng:NextNumber(2, 10)),
				C(x, y + .01, z) * CFrame.Angles(0, rng:NextNumber(-.17, .17), 0), tint, Enum.Material.Sand)
		end
	else
		decorate(sides,region)
	end
end

return function(world)
	-- O traçado e as margens simples ficam visíveis até a Neve.
	local layout = B.group(world, "Road")
	layout.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local scenery = B.group(world, "Scenery", "Folder")
	-- Solo contínuo sob o penhasco e o vale. Duas peças respeitam o limite de tamanho do Studio.
	for _, z in { 300, 1900 } do
		B.part(scenery, "Bedrock", V(1300, 36, 1600), C(0, -26, z), regions[1].Ridge, Enum.Material.Grass, true)
	end
	B.part(scenery, "Foothill", V(400, 8, road.StartZ), C(0, -4, road.StartZ / 2),
		regions[1].Bank, Enum.Material.Grass, true)
	for index, region in regions do
		regionParts(layout, scenery, index, region)
	end
end
