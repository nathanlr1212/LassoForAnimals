local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Profiles = require(script.Parent.Profiles)
local Economy = require(script.Parent.EconomyService)
local Data = {}
Data.__index = Data
local leaseSeconds = 180
local interval = 65

-- Simula a cópia por valor do DataStore sem habilitar APIs do Studio.
function Data.memory()
	local values = {}
	return {
		UpdateAsync = function(_,key,change)
			local nextValue = change(Profiles.copy(values[key]))
			if nextValue==nil then return nil end
			values[key] = Profiles.copy(nextValue)
			return Profiles.copy(nextValue)
		end,
	}
end

function Data.new(store, clock, waitFn)
	if not store then
		if RunService:IsStudio() then
			store = Data.memory()
		else
			store = game:GetService("DataStoreService"):GetDataStore("LassoForAnimals_Profiles")
		end
	end
	return setmetatable({store=store, now=clock or os.time, wait=waitFn or task.wait, active={}, pending=0, closing=false, failed=false},Data)
end

-- O transformador pode rodar várias vezes. Só o valor confirmado sai desta função.
function Data:update(key, transform, userId)
	for attempt=1,4 do
		local ok, result = pcall(function()
			return self.store:UpdateAsync(key,function(old,info)
				local result = transform(old)
				if result==nil then return nil end
				local owners = if info then table.clone(info:GetUserIds()) else {}
				if not table.find(owners,userId) then table.insert(owners,userId) end
				return result,owners,if info then info:GetMetadata() else {}
			end)
		end)
		if ok then return result end
		if attempt<4 then self.wait(2^(attempt-1)) end
	end
	return nil
end

function Data:load(userId)
	if self.closing then return nil,"DataError" end
	self.pending += 1
	local token = HttpService:GenerateGUID(false)
	local key = "u_"..userId
	local reason = "DataError"
	local value = self:update(key,function(old)
		reason = "DataError"
		local now = self.now()
		local lock = old and old.lock
		if lock then
			if lock.token==token then return old end
			if type(lock.expires)~="number" or type(lock.token)~="string" then return nil end
			if lock.expires>now then
				reason = "Locked"
				return nil
			end
		end
		local raw = old and (old.profile or old)
		local valid, p = pcall(Profiles.migrate,raw)
		if not valid then return nil end
		local offline = Economy.offline(p,now)
		p.cash += offline
		p.lastSeen = now
		return {profile=p, lock={token=token, expires=now+leaseSeconds, offline=offline}}
	end,userId)
	self.pending -= 1
	if not value or not value.lock or value.lock.token~=token then return nil,reason end
	local ticket = {
		key=key, token=token, userId=userId, profile=value.profile, offline=value.lock.offline,
		expires=value.lock.expires, nextSave=self.now()+interval+userId%23,
		saving=false, releasing=false, closed=false,
	}
	self.active[ticket] = true
	if self.closing then
		self:release(ticket)
		return nil,"DataError"
	end
	return ticket
end

function Data:save(ticket, final)
	if ticket.saving or ticket.closed or (ticket.releasing and not final) then return false end
	ticket.saving = true
	-- Uma cópia fixa evita salvar uma mistura de estados antes e depois do yield.
	local snapshot = Profiles.copy(ticket.profile)
	snapshot.lastSeen = self.now()
	local lost = false
	local value = self:update(ticket.key,function(old)
		if final and old and old.released==ticket.token then return old end
		local lock = old and old.lock
		if not lock or lock.token~=ticket.token then
			lost = true
			return nil
		end
		if final then return {profile=snapshot,released=ticket.token} end
		return {profile=snapshot,lock={token=ticket.token,expires=self.now()+leaseSeconds,offline=0}}
	end,ticket.userId)
	ticket.saving = false
	if not value then
		if lost then ticket.expires=0 end
		ticket.nextSave = self.now()+10
		return false
	end
	if not final then
		ticket.expires = value.lock.expires
		ticket.nextSave = self.now()+interval
	end
	ticket.profile.lastSeen = snapshot.lastSeen
	return true
end

function Data:release(ticket)
	if ticket.releasing then
		while not ticket.closed do self.wait(.05) end
		return ticket.saved
	end
	ticket.releasing = true
	while ticket.saving do self.wait(.05) end
	ticket.saved = self:save(ticket,true)
	ticket.closed = true
	self.active[ticket] = nil
	if not ticket.saved then
		self.failed = true
		warn("Falha ao encerrar perfil",ticket.key)
	end
	return ticket.saved
end

function Data:ready(ticket)
	return not self.closing and not ticket.releasing and self.now()<ticket.expires-10
end

function Data:step(ticket)
	if not self:ready(ticket) then return false end
	if self.now()>=ticket.nextSave and not ticket.saving then
		task.spawn(function()
			if not self:save(ticket,false) and not ticket.releasing then
				warn("Falha ao renovar perfil",ticket.key)
			end
		end)
	end
	return true
end

function Data:shutdown()
	self.closing = true
	local deadline = os.clock()+27
	for ticket in table.clone(self.active) do
		if not ticket.releasing then task.spawn(self.release,self,ticket) end
	end
	while (self.pending>0 or next(self.active)) and os.clock()<deadline do self.wait(.05) end
	return self.pending==0 and next(self.active)==nil and not self.failed
end
return Data
