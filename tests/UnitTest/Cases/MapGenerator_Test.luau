-- Contrato geométrico de MAP_DESIGN.md. Os testes constroem mundos fora do Workspace.
return function(t)
	local generate = require(game:GetService("ServerScriptService").MapGenerator).generate
	local expect = t.expect
	local V = Vector3.new

	local function fixture(callback)
		local folder = Instance.new("Folder")
		local ok, reason = pcall(callback, folder)
		folder:Destroy()
		if not ok then error(reason, 2) end
	end

	-- O mesmo comando pode ser executado duas vezes sem acumular ou apagar objetos vizinhos.
	t.test("regenera apenas o mundo marcado", function()
		fixture(function(container)
			local neighbor = Instance.new("Folder")
			neighbor.Parent = container
			local first = generate(container)
			local count = #first:GetDescendants()
			local second = generate(container)
			expect.equal(#container:GetChildren(), 2)
			expect.equal(neighbor.Parent, container)
			expect.equal(first.Parent, nil)
			expect.equal(#second:GetDescendants(), count)
		end)
	end)

	-- O nome reservado, sozinho, não autoriza a destruição de objetos manuais.
	t.test("recusa conflito de nome sem perder dados", function()
		fixture(function(container)
			local manual = Instance.new("Model")
			manual.Name = "LassoWorld"
			manual.Parent = container
			expect.throws(function() generate(container) end)
			expect.equal(manual.Parent, container)
			expect.equal(#container:GetChildren(), 1)
		end)
	end)

	-- Os oito intervalos cobrem [20, 2420] em +Z, com a mesma largura e travessia lateral.
	t.test("mantém uma única pista e os nove marcos de alcance", function()
		fixture(function(container)
			local road = generate(container).Road
			local ids = { "Farm", "Desert", "Haunted", "Robotic", "Jungle", "Sakura", "Ocean", "Snow" }
			local ranges = { 0, 150, 750, 3000, 15000, 75000, 300000, 1000000, 5000000 }
			expect.equal(#road:GetChildren(), #ids)
			expect.equal(road.ModelStreamingMode, Enum.ModelStreamingMode.Persistent)
			for i, id in ids do
				local part = road[id]
				local startZ = 20 + (i - 1) * 300
				expect.equal(part.Size.X, 160)
				expect.equal(part.Size.Z, 300)
				expect.equal(part.Position.X, 0)
				expect.equal(part.Position.Z, startZ + 150)
				expect.equal(part.Position.Y + part.Size.Y / 2, 0)
				expect.equal(part.Orientation, V(0, 0, 0))
				expect.equal(part:GetAttribute("StartZ"), startZ)
				expect.equal(part:GetAttribute("EndZ"), startZ + 300)
				expect.equal(part:GetAttribute("CrossingMinX"), -75)
				expect.equal(part:GetAttribute("CrossingMaxX"), 75)
				expect.equal(part:GetAttribute("EntryRange"), ranges[i])
				expect.equal(part:GetAttribute("EndRange"), ranges[i + 1])
			end
		end)
	end)

	-- Confere todos os cantos horizontais, inclusive em modelos rotacionados.
	t.test("mantém marcos carregáveis fora dos oitenta studs de cada margem",function()
		fixture(function(container)
			local world = generate(container)
			for id,asset in {Desert="Cactus",Haunted="Pumpkin",Robotic="Dynamo",Jungle="Ruin",
				Sakura="Cherry",Ocean="Coral",Snow="Fir"} do
				local scene = world.Scenery[id]
				expect.equal(scene.Landmarks.ModelStreamingMode,Enum.ModelStreamingMode.Persistent)
				local count = 0
				for _,model in scene:GetDescendants() do
					if model:IsA("Model") and model.Name==asset then
						count+=1
						for _,p in model:GetChildren() do
							local cf, size = p.CFrame,p.Size
							local extent = (math.abs(cf.RightVector.X)*size.X + math.abs(cf.UpVector.X)*size.Y
								+ math.abs(cf.LookVector.X)*size.Z)/2
							expect.truthy(math.abs(p.Position.X)-extent>80)
							expect.falsy(p.CanCollide or p.CanQuery)
						end
					end
				end
				expect.equal(count,8)
			end
		end)
	end)

	-- A plataforma tem o topo na mesma cota da grama e o nascimento fica no fundo.
	t.test("posiciona morro, mirante e spawn para +Z", function()
		fixture(function(container)
			local hill = generate(container).Hill
			local deck = hill.Platform
			expect.equal(deck.Size.X, 200)
			expect.equal(deck.Size.Z, 20)
			expect.equal(deck.Position, V(0, 60 - deck.Size.Y / 2, -10))
			expect.equal(hill.Meadow.Size.X, 320)
			expect.equal(hill.Meadow.Size.Z, 220)
			expect.equal(hill.Meadow.Position, V(0, 59.5, -130))
			expect.truthy(hill.HillSpawn:IsA("SpawnLocation"))
			expect.truthy(hill.HillSpawn.Position.Z < -195 and hill.HillSpawn.Position.Z >= -235)
			expect.near(hill.HillSpawn.CFrame.LookVector.Z, 1)
		end)
	end)

	-- Cada base tem 4+4 posições exclusivas, área de expansão e apoio para o futuro boneco.
	t.test("reserva seis bases e 48 slots", function()
		fixture(function(container)
			local plots = generate(container).Plots
			expect.equal(#plots:GetChildren(), 6)
			for i = 1, 6 do
				local plot = plots[string.format("Plot%02d", i)]
				local center = V(i <= 3 and 95 or -95, 60, -65 * ((i - 1) % 3 + 1))
				expect.equal(plot.Lot.Position, center)
				expect.equal(plot.Lot.Size.X, 110)
				expect.equal(plot.Lot.Size.Z, 55)
				expect.truthy(plot.OwnerSign.Board.Lettering.Caption.Text ~= "")
				expect.truthy(plot.TrainingStation.Dummy:IsA("Attachment"))
				expect.truthy(plot.ExpansionArea:IsA("BasePart"))
				expect.equal(#plot.Slots:GetChildren(), 8)
				local positions = {}
				local rear = 0
				for k = 1, 8 do
					local pad = plot.Slots["Slot" .. k]
					local offset = pad.Position - center
					expect.truthy(math.abs(offset.X) + pad.Size.X / 2 <= 55)
					expect.truthy(math.abs(offset.Z) + pad.Size.Z / 2 <= 27.5)
					expect.falsy(positions[pad.Position])
					positions[pad.Position] = true
					if offset.Z < 0 then rear += 1 end
				end
				expect.equal(rear, 4)
			end
		end)
	end)

	-- A área projetada de cada barraca cabe entre o caminho central e a cerca.
	t.test("mantém três lojas fora do corredor de 50 studs", function()
		fixture(function(container)
			local shops = generate(container).Shops
			expect.equal(#shops:GetChildren(), 3)
			for _, id in { "Lassos", "Sell", "Upgrades" } do
				local stall = shops[id]
				expect.truthy(stall.Header.Lettering.Caption.Text ~= "")
				for _, p in stall:GetChildren() do
					if not p:IsA("BasePart") then continue end
					local cf, size = p.CFrame, p.Size
					local half = (math.abs(cf.RightVector.X) * size.X + math.abs(cf.UpVector.X) * size.Y
						+ math.abs(cf.LookVector.X) * size.Z) / 2
					expect.truthy(math.abs(p.Position.X) - half >= 25)
					expect.truthy(math.abs(p.Position.X) + half <= 40)
				end
			end
		end)
	end)
end
