return function(t)
	local I = require(game.ServerScriptService.InventoryService)
	local E = require(game.ServerScriptService.EconomyService)
	local function mock()
		return {cash=0, plotCapacity=1, inventoryCapacity=1, animals={
			{id="a",biomeId="Farm",rarity=1,speciesId="Chicken",mutationId=1,sizeId=1,slot=1},
			{id="b",biomeId="Farm",rarity=5,speciesId="Horse",mutationId=2,sizeId=2},
		}}
	end
	-- As duas capacidades limitam transferências. IDs externos não são aceitos.
	t.test("recusa slot ocupado, mochila cheia e id alheio",function()
		local p=mock()
		t.expect.falsy(I.equip(p,"a",0))
		t.expect.falsy(I.equip(p,"b",1))
		t.expect.falsy(I.equip(p,"b",2))
		t.expect.falsy(I.equip(p,"other",0))
		t.expect.falsy(I.equip(p,"b",0/0))
		t.expect.equal(E.rate(p),1)
	end)
	-- A substituição preserva o total e deriva a renda apenas de equipados.
	t.test("equipa o melhor e paga segundos completos uma vez",function()
		local p=mock()
		I.best(p)
		t.expect.equal(p.animals[2].slot,1)
		t.expect.falsy(p.animals[1].slot)
		local session={profile=p,lastTick=0}
		t.expect.equal(E.tick(session,2.7),180)
		t.expect.equal(E.tick(session,2.8),0)
		t.expect.equal(p.cash,180)
	end)
	-- Favoritos, equipados e duplicatas invalidam a venda por inteiro.
	t.test("venda atômica com favoritos e repetição",function()
		local p=mock()
		I.favorite(p,"b")
		t.expect.falsy(I.sell(p,{"b"}))
		I.favorite(p,"b")
		t.expect.falsy(I.sell(p,{"b","a"}))
		t.expect.falsy(I.sell(p,{"b","b"}))
		t.expect.equal(#p.animals,2)
		t.expect.equal(p.cash,0)
		t.expect.truthy(I.sell(p,{"b"}))
		t.expect.falsy(I.sell(p,{"b"}))
		t.expect.equal(p.cash,5400)
	end)
end
