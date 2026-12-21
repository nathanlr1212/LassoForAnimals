-- Verifica a representação local, sem depender da publicação de malhas ou animações.
return function(t)
	local library = require(game:GetService("ServerScriptService").FarmLibrary)
	local expect = t.expect
	local function check(name, callback)
		local model = library.create(name)
		local ok, failure = pcall(callback, model)
		model:Destroy()
		if not ok then error(failure, 2) end
	end

	-- Cada espécie precisa de corpo, cabeça, membros, raiz e ponto de captura.
	t.test("monta os cinco rigs sem Humanoid e com uma única hitbox", function()
		for _, name in { "Chicken", "Pig", "Sheep", "Cow", "Horse" } do
			check(name, function(animal)
				expect.equal(animal.PrimaryPart, animal.Root)
				expect.equal(animal:GetAttribute("SpeciesId"), name)
				expect.truthy(animal.Root.Anchored)
				expect.truthy(animal.Root.CaptureAttachment:IsA("Attachment"))
				expect.truthy(animal.AnimationController.Animator:IsA("Animator"))
				expect.falsy(animal:FindFirstChildWhichIsA("Humanoid", true))
				expect.truthy(animal.Head and animal.Body and animal.HindL and animal.HindR)
				expect.equal(animal.Hitbox.Transparency, 1)
				local joints = 0
				for _, p in animal:GetDescendants() do
					if p:IsA("BasePart") then
						expect.falsy(p.CanCollide)
						expect.falsy(p.CanTouch)
						expect.equal(p.CanQuery, p == animal.Hitbox)
					elseif p:IsA("Motor6D") then
						expect.truthy(p.Part0 and p.Part1)
						joints += 1
					end
				end
				expect.equal(joints, 7)
			end)
		end
	end)

	-- O pivô local deve encostar no chão ao posicionar os modelos.
	t.test("alinha as patas ao solo e preserva a escala relativa", function()
		local previous = 0
		for _, name in { "Chicken", "Pig", "Sheep", "Cow", "Horse" } do
			check(name, function(animal)
				animal:PivotTo(CFrame.new(10, 60, 40))
				local box = animal.Hitbox
				expect.near(box.Position.Y - box.Size.Y / 2, 60, .01)
				expect.truthy(box.Size.Y > previous)
				previous = box.Size.Y
			end)
		end
	end)

	-- O laço é uma ferramenta não ancorada com dois pontos para o Beam futuro.
	t.test("prepara cabo e argola para equipar", function()
		check("OldRope", function(tool)
			expect.truthy(tool:IsA("Tool") and tool.RequiresHandle)
			expect.truthy(tool.Handle.RopeOrigin:IsA("Attachment"))
			expect.truthy(tool.Handle.LoopAttachment:IsA("Attachment"))
			for _, p in tool:GetDescendants() do
				if p:IsA("BasePart") then
					expect.falsy(p.CanCollide or p.Anchored)
					if p ~= tool.Handle then
						expect.equal(p.WeldConstraint.Part0, tool.Handle)
					end
				end
			end
		end)
	end)

	-- Catálogo alinhado à renda por região e aos textos que a interface exibe.
	t.test("confere quarenta espécies, modelos e multiplicadores",function()
		local rs = game.ReplicatedStorage
		local catalog = require(rs.Configs.Animals)
		local stats = require(rs.Shared.AnimalStats)
		local labels = require(rs.Shared.Strings).Species
		local base = {1,3,7,15,40}
		local multiplier = {1,4,12,35,100,300,900,2700}
		local seen = {}
		for i,region in require(rs.Configs.Biomes) do
			local list = catalog[region.Id]
			expect.equal(#list,5)
			local sum = 0
			for rank,species in list do
				local id = species.id
				expect.falsy(seen[id])
				seen[id]=true
				sum+=species.weight
				expect.truthy(labels[id])
				expect.equal(species.rarity,rank)
				local value = stats.income({biomeId=region.Id,speciesId=id,rarity=rank,sizeId=1,mutationId=1})
				expect.equal(value,base[rank]*multiplier[i])
				check(id,function(model)
					expect.truthy(model.Root.CaptureAttachment)
					expect.truthy(model.AnimationController.Animator)
					expect.truthy(model.Hitbox.CanQuery and model.Hitbox.Size.Magnitude>1)
					expect.near(model.Hitbox.Position.Y-model.Hitbox.Size.Y/2,0,.015)
				end)
			end
			expect.equal(sum,100)
		end
	end)

	-- A geometria específica de cada compra mantém o contrato da ferramenta e do alvo.
	t.test("confere os seis equipamentos ativos e os seis alvos",function()
		local rs = game.ReplicatedStorage
		local shops = require(game.ServerScriptService.ShopService)
		for _,id in require(rs.Configs.Lassos).Order do
			local tool = shops.createTool(id)
			expect.equal(tool:GetAttribute("LassoId"),id)
			expect.truthy(tool.Handle.LoopAttachment and tool.Handle.RopeOrigin)
			expect.truthy(tool:IsA("Tool") and not tool.CanBeDropped)
			tool:Destroy()
		end
		for _,level in require(rs.Configs.Training).Levels do
			check(level.model,function(dummy)
				expect.truthy(dummy.Root.TrainingTarget:IsA("Attachment"))
			end)
		end
	end)

	-- O alvo do boneco fica à frente do peito, acima da base.
	t.test("monta o boneco com alvo frontal", function()
		check("WoodDummy", function(model)
			local target = model.Root.TrainingTarget
			expect.truthy(target.Position.Z > 0)
			expect.truthy(target.Position.Y > 2 and target.Position.Y < 4)
			expect.truthy(model.Root.Anchored)
		end)
	end)
end
