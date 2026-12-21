return function(t)
	local services = game.ServerScriptService
	local profiles = require(services.Profiles)
	local Data = require(services.DataService)
	local function instant() end
	local function make(store)
		local time = {now=1000000}
		return Data.new(store or Data.memory(),function() return time.now end,instant), time
	end
	local function animal(id,slot)
		return {id=id,slot=slot,biomeId="Farm",speciesId="Cow",rarity=4,sizeId=1,
			mutationId=1,capturedAt=15,favorite=false}
	end

	-- Um erro persistente nunca produz uma sessão gravável.
	t.test("falha de leitura após quatro tentativas",function()
		local attempts = 0
		local data = make({UpdateAsync=function()
			attempts += 1
			error("teste de indisponibilidade")
		end})
		local user, code = data:load(1)
		t.expect.equal(attempts,4)
		t.expect.falsy(user)
		t.expect.equal(code,"DataError")
		t.expect.falsy(next(data.active))
		t.expect.equal(data.pending,0)
	end)

	-- O formato anterior é lido sem alterar a tabela recebida.
	t.test("migra v1 e preserva descoberta e progresso",function()
		local old = {schemaVersion=1, range=355,cash=843,animals={animal("a",2)}}
		local store = Data.memory()
		store:UpdateAsync("u_1",function() return old end)
		local p = make(store):load(1).profile
		t.expect.equal(p.schemaVersion,2)
		t.expect.equal(p.cash,843)
		t.expect.equal(p.range,355)
		t.expect.truthy(p.discoveredSpecies.Cow)
		t.expect.equal(p.animals[1].slot,2)
		t.expect.equal(old.schemaVersion,1)
	end)

	-- Sem conhecimento do esquema ou com slots duplicados a chave fica intocada.
	t.test("recusa versão futura e colisão de slots",function()
		local bad = profiles.new()
		bad.animals = {animal("a",1),animal("b",1)}
		for _,raw in {bad,{schemaVersion=999,cash=93},{schemaVersion=1}} do
			local store = Data.memory()
			store:UpdateAsync("u_1",function() return raw end)
			t.expect.falsy(make(store):load(1))
			local after = store:UpdateAsync("u_1",function(value) return value end)
			t.expect.deepEqual(after,raw)
		end
	end)

	-- Apenas os equipados rendem, sem pagar a sessão inteira em caso de reentrada.
	t.test("oito horas a 25% e reentrada imediata",function()
		local data,time = make()
		local user = data:load(1)
		user.profile.animals = {animal("a",1),animal("b",nil)}
		user.profile.cash = 5
		t.expect.truthy(data:release(user))
		time.now += 48*3600
		local back = data:load(1)
		t.expect.equal(back.offline,108000)
		t.expect.equal(back.profile.cash,108005)
		data:release(back)
		t.expect.equal(data:load(1).profile.cash,108005)
	end)

	-- Simula erro de rede após o commit e antes da resposta ao servidor.
	t.test("resposta perdida não duplica crédito",function()
		local store = Data.memory()
		local p = profiles.new()
		p.animals = {animal("a",1)}
		p.lastSeen = 999960
		store:UpdateAsync("u_1",function() return p end)
		local attempts = 0
		local data = make({UpdateAsync=function(_,key,transform)
			attempts += 1
			local result = store:UpdateAsync(key,transform)
			if attempts==1 or attempts==3 then error("resposta perdida") end
			return result
		end})
		local user = data:load(1)
		t.expect.equal(user.offline,150)
		t.expect.equal(user.profile.cash,150)
		t.expect.truthy(data:release(user))
		t.expect.equal(attempts,4)
		t.expect.equal(data:load(1).profile.cash,150)
	end)

	-- Uma sessão vencida não consegue gravar por cima da nova sessão.
	t.test("trava exclusiva, expiração e tentativa de gravação antiga",function()
		local data,time = make()
		local user = data:load(1)
		local second, reason = data:load(1)
		t.expect.falsy(second)
		t.expect.equal(reason,"Locked")
		time.now += 200
		t.expect.falsy(data:ready(user))
		local current = data:load(1)
		current.profile.cash = 31
		user.profile.cash = 94
		t.expect.falsy(data:save(user,false))
		t.expect.truthy(data:release(current))
		t.expect.equal(data:load(1).profile.cash,31)
	end)

	-- O contrato real de UpdateAsync devolve donos e metadados pelo callback.
	t.test("mantém identificadores e metadados no callback",function()
		local info = {
			GetUserIds=function() return {20} end,
			GetMetadata=function() return {origin="v1"} end,
		}
		local owners,meta
		local data = make({UpdateAsync=function(_,key,change,...)
			assert(key=="u_12" and select("#",...)==0)
			local value
			value,owners,meta = change(nil,info)
			return value
		end})
		t.expect.truthy(data:load(12))
		t.expect.deepEqual(owners,{20,12})
		t.expect.equal(meta.origin,"v1")
	end)

	-- A última gravação precisa incluir o que mudou durante um autosave.
	t.test("desligamento aguarda salvamento em voo",function()
		local store = Data.memory()
		local data = Data.new({UpdateAsync=function(_,key,change)
			task.wait(.02)
			return store:UpdateAsync(key,change)
		end})
		local user = data:load(8)
		user.profile.cash = 100
		task.spawn(data.save,data,user,false)
		t.expect.truthy(user.saving)
		user.profile.cash = 205
		t.expect.truthy(data:shutdown())
		t.expect.equal(make(store):load(8).profile.cash,205)
	end)

	-- Todas as sessões ativas são gravadas e liberadas mesmo sem PlayerRemoving.
	t.test("autosave escalonado e encerramento com seis perfis",function()
		local store = Data.memory()
		local data, time = make(store)
		local first = data:load(1)
		first.profile.cash = 1
		for i=2,6 do
			local user = data:load(i)
			user.profile.cash = i
			t.expect.truthy(user.nextSave>first.nextSave)
		end
		local previous = first.expires
		time.now = first.nextSave
		t.expect.truthy(data:step(first))
		t.expect.truthy(first.expires>previous)
		first.profile.cash = 41
		t.expect.truthy(data:shutdown())
		t.expect.falsy(data:load(1))
		local nextServer = make(store)
		for i=1,6 do
			t.expect.equal(nextServer:load(i).profile.cash,i==1 and 41 or i)
		end
	end)
end
