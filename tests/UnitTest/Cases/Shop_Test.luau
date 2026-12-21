return function(t)
	local services = game.ServerScriptService
	local profiles = require(services.Profiles)
	local shops = require(services.ShopService)

	-- Saldo e posse vêm do servidor, inclusive para equipar de novo.
	t.test("não debita sem saldo nem vende duas vezes",function()
		local p = profiles.new()
		p.cash = 999
		t.expect.falsy(shops.purchase(p,"Leather","Lassos"))
		t.expect.falsy(shops.equip(p,"Leather"))
		t.expect.equal(p.cash,999)
		p.cash = 3000
		t.expect.falsy(shops.purchase(p,"Leather","Upgrades"))
		t.expect.truthy(shops.purchase(p,"Leather","Lassos"))
		t.expect.equal(p.equippedLasso,"Leather")
		t.expect.falsy(shops.purchase(p,"Leather","Lassos"))
		t.expect.truthy(shops.equip(p,"OldRope"))
		t.expect.truthy(shops.equip(p,"Leather"))
		t.expect.equal(p.cash,2000)
	end)

	-- Cada nível é endereçado explicitamente, sem avançar em mensagens repetidas.
	t.test("treino e armazenamento validam nível e custo",function()
		local p = profiles.new()
		p.cash = 7000
		t.expect.falsy(shops.purchase(p,"Training:3","Upgrades"))
		t.expect.truthy(shops.purchase(p,"Training:2","Upgrades"))
		t.expect.falsy(shops.purchase(p,"Training:2","Upgrades"))
		t.expect.equal(p.trainingLevel,2)
		t.expect.truthy(shops.purchase(p,"Storage:40","Upgrades"))
		t.expect.falsy(shops.purchase(p,"Storage:40","Upgrades"))
		t.expect.truthy(shops.purchase(p,"Storage:50","Upgrades"))
		t.expect.equal(p.cash,700)
	end)

	-- Os últimos dois patamares somam cinco espaços cada.
	t.test("expande oito vezes até trinta e limita o preço",function()
		local p = profiles.new()
		p.cash = 510000
		for _,n in {10,12,14,16,18,20,25,30} do
			t.expect.truthy(shops.purchase(p,"Plot:"..n,"Upgrades"))
			t.expect.falsy(shops.purchase(p,"Plot:"..n,"Upgrades"))
		end
		t.expect.equal(p.cash,0)
		t.expect.equal(p.plotCapacity,30)
		p.cash = 1e7
		t.expect.falsy(shops.purchase(p,"Plot:35","Upgrades"))
		t.expect.falsy(shops.purchase(p,{},"Upgrades"))
	end)
end
