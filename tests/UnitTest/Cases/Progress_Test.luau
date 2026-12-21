return function(t)
	local services = game.ServerScriptService
	local Quest = require(services.QuestService)
	local Reward = require(services.RewardService)
	local Profiles = require(services.Profiles)
	local events = require(game.ReplicatedStorage.Configs.Events)

	-- Uma meta diária só reabre após a mudança de dia UTC e novo progresso.
	t.test("limita resgates diários e ignora pedidos adulterados",function()
		local p = Profiles.new()
		t.expect.falsy(Reward.claim(p,{},1))
		t.expect.falsy(Reward.claim(p,"Capture",1))
		Quest.add(p,"Capture",3,25)
		t.expect.truthy(Reward.claim(p,"Capture",25))
		t.expect.falsy(Reward.claim(p,"Capture",26))
		t.expect.falsy(Reward.claim(p,"Capture",86400))
		Quest.add(p,"Capture",3,86400)
		t.expect.truthy(Reward.claim(p,"Capture",86401))
		t.expect.equal(p.cash,500)
	end)

	-- Vender não apaga descoberta e a troca de dia não repõe o prêmio do índice.
	t.test("concede uma única vez por coleção completa",function()
		local p = Profiles.new()
		t.expect.falsy(Reward.claim(p,"Index:Farm",0))
		for _,a in require(game.ReplicatedStorage.Configs.Animals).Farm do
			p.discoveredSpecies[a.id] = true
		end
		t.expect.truthy(Reward.claim(p,"Index:Farm",1))
		t.expect.falsy(Reward.claim(p,"Index:Farm",86400))
		t.expect.equal(p.cash,1000)
	end)

	-- Ações fora da etapa não concluem o tutorial. O tempo só conta durante a sessão.
	t.test("tutorial em ordem e recompensa de cinco minutos",function()
		local p = Profiles.new()
		Quest.add(p,"Equip",1,51)
		t.expect.equal(p.tutorialStep,1)
		for _,step in events.Steps do Quest.add(p,step,1,55) end
		t.expect.equal(p.tutorialStep,6)
		local s = {profile=p,lastPlay=50}
		Quest.tick(s,349,0)
		t.expect.falsy(Reward.claim(p,"Time5",349))
		Quest.tick(s,350,0)
		t.expect.truthy(Reward.claim(p,"Time5",350))
		t.expect.falsy(Reward.claim(p,"Time5",351))
	end)

	-- O mesmo relógio controla a interface e o multiplicador aplicado no servidor.
	t.test("alterna eventos por janela UTC e dobra treino apenas na janela",function()
		t.expect.equal(events.current(0),"Luck")
		t.expect.equal(events.current(300),nil)
		t.expect.equal(events.current(900),"Training")
		t.expect.equal(events.current(1800),"Mutations")
		t.expect.equal(events.current(2700),"Luck")
		local s = {profile=Profiles.new()}
		local train = require(services.TrainingService)
		train.gain(s,900)
		train.gain(s,1200)
		t.expect.equal(s.profile.range,165)
	end)
end
