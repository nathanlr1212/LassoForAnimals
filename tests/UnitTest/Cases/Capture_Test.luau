return function(t)
	local Aim = require(game.ReplicatedStorage.Shared.Aim)
	local Capture = require(game.ServerScriptService.CaptureService)
	local Profiles = require(game.ServerScriptService.Profiles)
	local V = Vector3.new

	-- Rejeita valores inválidos antes de qualquer consulta espacial.
	t.test("valida números, sentido e comprimento da direção", function()
		for _, bad in { {}, "x", V(0/0, 1, 1), V(0, 0, math.huge), V(0, 0, 0), V(0, 0, -1), V(0, 0, 3) } do
			t.expect.falsy(Aim.validDirection(bad))
		end
		t.expect.truthy(Aim.validDirection(V(0, -.5, 1).Unit))
		t.expect.falsy(Aim.aligned(V(0, 0, 1), V(9, 0, 65), 3))
	end)

	-- Só o piso compartilhado aceita lançamentos.
	t.test("bloqueia capturas fora da plataforma", function()
		t.expect.truthy(Aim.onDeck(V(100, 62, -20)))
		for _, p in { V(0, 62, -21), V(101, 62, -4), V(0, 62, 1), V(0, 3, 0) } do
			t.expect.falsy(Aim.onDeck(p))
		end
	end)

	-- Dois perfis tentam consumir o mesmo registro, com apenas uma concessão.
	t.test("dois jogadores disputam um alvo sem duplicação", function()
		local first = {profile = Profiles.new()}
		local second = {profile = Profiles.new()}
		local item = { speciesId = "Chicken" }
		local function roll() return {id = "a"} end
		local function consume() return true end
		t.expect.truthy(Capture.commit(first, item, 0, roll, consume))
		t.expect.falsy(Capture.commit(second, item, 0, roll, consume))
		t.expect.equal(#first.profile.animals, 1)
		t.expect.equal(#second.profile.animals, 0)
	end)

	-- Nenhum item é creditado quando o sorteio falha.
	t.test("libera reserva após erro", function()
		local session = {profile = Profiles.new()}
		local item = {speciesId = "Chicken", reserved = nil}
		t.expect.falsy(Capture.commit(session, item, 0, error, function() return true end))
		t.expect.falsy(item.reserved)
		t.expect.equal(#session.profile.animals, 0)
	end)
end
