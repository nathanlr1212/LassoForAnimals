return function(t)
	local luck = require(game.ServerScriptService.LuckService)
	local cfg = game.ReplicatedStorage.Configs
	-- Intervalos estratificados, sem ruído aleatório no teste da distribuição.
	t.test("sorte um reproduz os pesos declarados", function()
		for _,options in {require(cfg.Sizes),require(cfg.Mutations)} do
			local counts = {0,0,0,0,0}
			for i=1,10000 do
				local id = luck.pick(options,1,(i-.5)/10000)
				counts[id] += 1
			end
			for i,v in options do t.expect.near(counts[i],100*v.weight) end
		end
	end)
	-- A última faixa ganha massa de probabilidade até o limite.
	t.test("normaliza e limita a sorte", function()
		local sizes = require(cfg.Sizes)
		local _,a = luck.pick(sizes,1,.99999)
		local _,b = luck.pick(sizes,100,.99999)
		local _,c = luck.pick(sizes,729,.99999)
		t.expect.truthy(b>a and b<1)
		t.expect.equal(b,c)
	end)
end
