return function(t)
	local range = require(game.ReplicatedStorage.Shared.Range)
	local training = require(game.ServerScriptService.TrainingService)
	-- Todos os marcos e a interpolação entre o primeiro e o segundo limite.
	t.test("converte alcance em Z e limita os extremos", function()
		for i,v in {0,150,750,3000,15000,75000,300000,1000000,5000000} do
			t.expect.equal(range.toZ(v),20+300*(i-1))
			t.expect.equal(range.required(20+300*(i-1)),v)
		end
		t.expect.equal(range.toZ(450),470)
		t.expect.equal(range.toZ(-1),20)
		t.expect.equal(range.toZ(1e12),2420)
		t.expect.throws(function() range.toZ(0/0) end)
	end)
	-- Intervalo medido só no servidor. Não é recebido ganho do cliente.
	t.test("treino respeita intervalo e nível", function()
		local s = {profile = {range=150,trainingLevel=1}}
		t.expect.truthy(training.gain(s,0))
		t.expect.falsy(training.gain(s,.84))
		t.expect.equal(s.profile.range,155)
		s.profile.trainingLevel=2
		t.expect.truthy(training.gain(s,.85))
		t.expect.equal(s.profile.range,170)
	end)
end
