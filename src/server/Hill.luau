local storage = game:GetService("ReplicatedStorage")
local cfg = require(storage.Configs.Map)
local strings = require(storage.Shared.Strings)
local B = require(script.Parent.Construction)
local farmLibrary = require(script.Parent.FarmLibrary)
local V, C, hex = Vector3.new, CFrame.new, Color3.fromHex
local hill, deck, plot = cfg.Hill, cfg.Deck, cfg.Plot
local top = hill.Top
local grass, straw, dirt = hex("90cf43"), hex("ffda80"), hex("d69861")
local wood, bark = hex("bd743d"), hex("79462e")
local towardSpawn = V(0, 0, -1)

local function lantern(parent, x, z)
	local post = B.group(parent, "Lantern")
	B.part(post, "Post", V(.95, 8, .95), C(x, top + 4, z), bark, Enum.Material.Wood, true)
	B.part(post, "Base", V(1.65, 1.6, 1.65), C(x, top + .8, z), wood, Enum.Material.Wood)
	B.part(post, "Light", V(1.55, 2, 1.55), C(x, top + 9, z), straw, Enum.Material.Neon)
	for _, h in { 8, 10 } do
		B.part(post, "Cap", V(2.2, .4, 2.2), C(x, top + h, z), hex("294455"))
	end
	B.part(post, "Finial", V(1.1, .7, 1.1), C(x, top + 10.5, z), hex("426179"))
end

local function ground(parent)
	local half, length = hill.HalfWidth, hill.FrontZ - hill.BackZ
	local mid = hill.BackZ + length / 2
	local layers = {
		-- altura da face superior, acréscimo lateral e recuo do talude traseiro
		{ 16, 34, 32, "86543c" }, { 35, 21, 19, "ad633f" },
		{ top - 4, 8, 8, "c5804a" }, { top - 1, 0, 0, "609d34" },
	}
	local base = -8
	for i, layer in layers do
		local y, extra, back, color = table.unpack(layer)
		B.part(parent, "Cliff" .. i, V(2 * (half + extra), y - base, length + back),
			C(0, (base + y) / 2, mid - back / 2), hex(color), Enum.Material.Ground, true)
		base = y
	end
	-- Taludes laterais sustentados no vale, sem avançar na frente do penhasco.
	for _, side in { -1, 1 } do
		for i = 1, 6 do
			local height = 31 + (i * 17) % 20
			local pos = C(side * (half + 24), 0, -20 - (i - 1) * 40)
				* CFrame.Angles(0, 0, side * .47)
			B.part(parent, "Slope", V(38, height + 16, 40), pos * C(0, height / 2 - 6, 0),
				hex("ab683e"), Enum.Material.Rock, true)
			B.part(parent, "SlopeTurf", V(39, 3, 40), pos * C(0, height + 3.5, 0), grass, Enum.Material.Grass)
		end
	end

	-- O deck ocupa o recorte central da última camada, com a mesma cota da grama.
	B.part(parent, "Meadow", V(half * 2, 1, length - deck.Depth),
		C(0, top - .5, mid - deck.Depth / 2), grass, Enum.Material.Grass, true)
	for _, side in { -1, 1 } do
		local margin = half - deck.Width / 2
		B.part(parent, "Shoulder", V(margin, 1, deck.Depth),
			C(side * (half - margin / 2), top - .5, -deck.Depth / 2), grass, Enum.Material.Grass, true)
	end
	B.part(parent, "Platform", V(deck.Width, 1, deck.Depth),
		C(0, top - .5, -deck.Depth / 2), hex("c88950"), Enum.Material.WoodPlanks, true)
	for i = 0, 9 do
		B.part(parent, "Plank", V(deck.Width, .05, 1.92), C(0, top, -1 - 2 * i),
			i % 2 == 0 and hex("e4a761") or hex("dc9852"), Enum.Material.Wood)
	end
	B.part(parent, "Lip", V(deck.Width, .2, .45), C(0, top, -.24), straw)
	for x = -90, 90, 15 do
		B.part(parent, "Marker", V(.4, .08, 1.65), C(x, top + .02, -1.15), bark)
	end
	for _, side in { -1, 1 } do
		B.sign(parent, "Lookout", V(side * 48, top + 6, -23), towardSpawn, 14, 3.6, strings.Lookout)
	end

	local pathLength = length - deck.Depth
	B.part(parent, "Path", V(2 * hill.CorridorHalfWidth, .1, pathLength),
		C(0, top, hill.BackZ + pathLength / 2), dirt, Enum.Material.Sand)
	for _, side in { -1, 1 } do
		for _, z in { -231, -182, -117, -52, -22 } do
			lantern(parent, side * 26.6, z)
		end
		for _, z in { -162.5, -97.5, -32.5 } do
			if (z == -97.5 and side == 1) or (z ~= -97.5 and side == -1) then
				B.asset(parent, "Oak", C(side * 33, top, z), 1.15, true)
				B.asset(parent, "Hay", C(side * 31, top, z - 5) * CFrame.Angles(0, .4, 0), 1, true)
			end
		end
		B.part(parent, "PathEdge", V(1.4, .12, pathLength),
			C(side * (hill.CorridorHalfWidth - .7), top, hill.BackZ + pathLength / 2), straw)
		for _, z in { -205, -200, -140, -135, -75, -70 } do
			B.part(parent, "Arrow", V(4.75, .09, 1.25),
				C(side * 1.85, top + .045, z) * CFrame.Angles(0, side * .62, 0), hex("fff0b3"))
		end
		for _, z in { -232, -164, -100, -30, -9 } do
			local scale = z == -9 and 1.35 or 1
			local x = z > -36 and 122 or 79
			B.asset(parent, "Oak", C(side * x, top, z), scale, true)
			B.asset(parent, "Oak", C(side * 145, top, z + 2), scale * .86, true)
		end
	end

	local spawn = B.part(parent, "HillSpawn", V(12, .2, 10),
		C(0, top + .1, cfg.SpawnZ) * CFrame.Angles(0, math.pi, 0),
		straw, nil, true, "SpawnLocation")
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.CanTouch = false
end

local function boundaries(world)
	local walls = B.group(world, "Barriers")
	walls.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local function wall(name, x, z, width, depth)
		local p = B.part(walls, name, V(width, 32, depth), C(x, top + 15, z), grass, nil, true)
		p.Transparency = 1
		p.CastShadow = false
	end
	wall("Front", 0, hill.FrontZ + .5, 2 * hill.HalfWidth + 2, 1)
	wall("Rear", 0, hill.BackZ - .5, 2 * hill.HalfWidth + 2, 1)
	for _, side in { -1, 1 } do
		wall(side == 1 and "Left" or "Right", side * (hill.HalfWidth + .5),
			(hill.BackZ + hill.FrontZ) / 2, 1, hill.FrontZ - hill.BackZ)
	end
end

local function paddock(parent, number, side, z)
	local x = side * plot.CenterX
	local front = plot.CenterX - plot.Width / 2
	local inward = V(-side, 0, 0)
	local base = B.group(parent, string.format("Plot%02d", number))
	base:SetAttribute("PlotId", number)
	base:SetAttribute("InitialCapacity", 8)
	base:SetAttribute("MaxCapacity", 30)
	base.WorldPivot = C(x, top, z)
	B.part(base, "Lot", V(plot.Width, .16, plot.Depth), C(x, top, z), hex("addb5e"), Enum.Material.Grass)
	local aisle = 137 - hill.CorridorHalfWidth
	B.part(base, "Entrance", V(aisle, .2, 12), C(side * (137 - aisle / 2), top, z), dirt, Enum.Material.Sand)
	local fence = B.group(base, "Boundary")
	for _, edge in { -1, 1 } do
		for i = -2, 2 do
			B.asset(fence, "Fence", C(x + 21.5 * i, top, z + edge * 26.5), 1.07, true)
		end
		B.asset(fence, "Fence", C(side * (front + 1), top, z + edge * 18)
			* CFrame.Angles(0, math.pi / 2, 0), .9, true)
	end
	for i = -1, 1 do
		B.asset(fence, "Fence", C(side * (plot.CenterX + plot.Width / 2 - 1), top, z + 17.5 * i)
			* CFrame.Angles(0, math.pi / 2, 0), .87, true)
	end
	B.sign(base, "OwnerSign", V(side * front, top + 6.2, z - 16), inward, 15, 3.5,
		string.format(strings.Owner, number))
	local slots = B.group(base, "Slots", "Folder")
	for row = 0, 1 do
		for column = 0, 3 do
			local index = row * 4 + column + 1
			local pos = C(side * (front + 16 + column * 16), top, z + (row == 0 and -15 or 15))
			local pad = B.part(slots, "Slot" .. index, V(12, .36, 12), pos * C(0, .18, 0), wood, Enum.Material.Wood, true)
			pad:SetAttribute("Slot", index)
			B.part(pad, "Mat", V(11, .08, 11), pos * C(0, .38, 0), hex("ffe298"), Enum.Material.Sand)
			local point = Instance.new("Attachment")
			point.Name = "Display"
			point.Position = V(0, .24, 0)
			point.Parent = pad
		end
	end
	local training = B.part(base, "TrainingStation", V(20, .4, 14), C(131 * side, top + .2, z + 15),
		wood, Enum.Material.WoodPlanks, true)
	local anchor = Instance.new("Attachment")
	anchor.Name = "Dummy"
	anchor.Position = V(0, .2, 0)
	anchor.Parent = training
	farmLibrary.placeDummy(training, inward)
	B.part(base, "ExpansionArea", V(24, .22, 15), C(131 * side, top, z - 15), hex("92be50"), Enum.Material.Grass)
	B.sign(base, "TrainingSign", V(144 * side, top + 5, z + 15), inward, 12, 3, strings.Training)
	B.sign(base, "ExpansionSign", V(144 * side, top + 5, z - 15), inward, 12, 3, strings.Expansion)
end

local function stalls(parent)
	for _, shop in cfg.Shops do
		local side = math.sign(shop.X)
		local pivot = C(shop.X, top, shop.Z) * CFrame.Angles(0, -side * math.pi / 2, 0)
		local stall = B.asset(parent, "Stall", pivot, 1, true, { Canvas = hex(shop.Color) })
		stall.Name = shop.Id
		stall:SetAttribute("ShopId", shop.Id)
		B.lettering(stall.Header, strings.Shops[shop.Id], Enum.NormalId.Back)
		-- Origem do balconista acima do piso da barraca.
		local point = Instance.new("Attachment")
		point.Name = "Vendor"
		point.Position = V(0, stall.Base.Size.Y / 2, 0)
		point.Parent = stall.Base
		B.asset(stall, "Vendor", point.WorldCFrame, 1, false, {Canvas=hex(shop.Color)})
	end
end

return function(world)
	ground(B.group(world, "Hill"))
	boundaries(world)
	local plots = B.group(world, "Plots", "Folder")
	for row, z in plot.Rows do
		paddock(plots, row, 1, z)
		paddock(plots, row + #plot.Rows, -1, z)
	end
	stalls(B.group(world, "Shops", "Folder"))
end
