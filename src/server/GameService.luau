local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Shops = require(script.Parent.ShopService)
local S = require(RS.Shared.Strings)
local Data = require(script.Parent.DataService)
local data = Data.new()
local loading = {}
local Capture = require(script.Parent.CaptureService)
local Plots = require(script.Parent.PlotService)
local Training = require(script.Parent.TrainingService)
local Inventory = require(script.Parent.InventoryService)
local Quest = require(script.Parent.QuestService)
local Reward = require(script.Parent.RewardService)
local Economy = require(script.Parent.EconomyService)
local sessions = {}
local service = {}
local events: {[string]: RemoteEvent} = {}

local function send(session)
	events.State:FireClient(session.player, session.profile, session.plot and session.plot:GetAttribute("PlotId"),session.ticket.offline)
end

local function giveTool(session, character)
	local player = session.player
	local backpack = player:WaitForChild("Backpack", 10)
	if not backpack or player.Character ~= character or sessions[player] ~= session then return end
	local previous = session.tool
	local held = previous and previous.Parent==character
	local tool = Shops.createTool(session.profile.equippedLasso)
	if previous then previous:Destroy() end
	session.tool = tool
	tool.Parent = backpack
	local human = character:FindFirstChildOfClass("Humanoid")
	if held and human then human:EquipTool(tool) end
end

local function join(player)
	if sessions[player] or loading[player] or data.closing then return end
	loading[player] = true
	local ticket,reason = data:load(player.UserId)
	loading[player] = nil
	if not ticket then
		if player.Parent==Players and not data.closing then player:Kick(S[reason]) end
		return
	end
	if player.Parent~=Players or not data:ready(ticket) then
		data:release(ticket)
		return
	end
	local session = { player=player, ticket=ticket, profile=ticket.profile, nextThrow=0, nextAction={} }
	if not Plots.assign(session) then
		player:Kick(S.NoPlot)
		data:release(ticket)
		return
	end
	sessions[player] = session
	session.lastTick = workspace:GetServerTimeNow()
	session.lastPlay = session.lastTick
	Quest.daily(session.profile,session.lastTick)
	Plots.refresh(session)
	session.connection = player.CharacterAdded:Connect(function(character) giveTool(session, character) end)
	if player.Character then task.spawn(giveTool, session, player.Character) end
	send(session)
end

local function leave(player)
	local session = sessions[player]
	if not session then return end
	sessions[player] = nil
	session.connection:Disconnect()
	Plots.release(session)
	data:release(session.ticket)
end

local function listen(action, seconds, handler)
	local event = events[action]
	event.OnServerEvent:Connect(function(player, ...)
		local session = sessions[player]
		if not session or not data:ready(session.ticket) then return end
		local now = workspace:GetServerTimeNow()
		if now < (session.nextAction[action] or 0) then return end
		session.nextAction[action] = now + seconds
		handler(session, now, ...)
	end)
end

function service.start()
	for _, name in { "CaptureRequest", "CaptureResult", "RequestState", "State", "TrainRequest", "TrainResult",
		"EquipRequest", "BestRequest", "FavoriteRequest", "SellRequest", "ActionResult", "Balance", "BuyRequest", "EquipLassoRequest", "OpenShop", "ClaimRequest", "Progress", "SettingsRequest" } do
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = RS.Remotes
		events[name] = event
	end
	listen("RequestState", .5, send)
	Shops.start(function(player, id)
		local session = sessions[player]
		local now = workspace:GetServerTimeNow()
		if session and now >= (session.nextAction.OpenShop or 0) then
			session.nextAction.OpenShop = now + .45
			events.OpenShop:FireClient(player,id)
		end
	end)
	local function action(name, callback)
		listen(name, name=="BuyRequest" and .5 or .16,function(session,now,...)
			local ok,reason,amount
			if not session.plot then
				ok,reason = false,"NoBase"
			elseif name=="BuyRequest" then
				ok,reason,amount = callback(session,...)
			else
				ok,reason,amount = callback(session.profile,...)
			end
			if ok then
				if reason=="Bought" or reason=="Upgrade" then
					Quest.add(session.profile,"Buy",1,now)
				elseif reason=="Equipped" or (reason=="Best" and #session.profile.animals>0) then
					Quest.add(session.profile,"Equip",1,now)
				end
				local tool = session.tool
				if tool and session.player.Character and tool:GetAttribute("LassoId") ~= session.profile.equippedLasso then
					giveTool(session,session.player.Character)
				end
				Plots.refresh(session)
				send(session)
			end
			events.ActionResult:FireClient(session.player,ok,reason,amount)
		end)
	end
	listen("SettingsRequest",.12,function(session,_,key,value)
		if type(key)~="string" or type(value)~="boolean" or not S.Options[key] then return end
		session.profile.settings[key]=value
		send(session)
	end)
	listen("ClaimRequest",.25,function(session,now,id)
		local ok,reason,amount = Reward.claim(session.profile,id,now)
		if ok then send(session) end
		events.ActionResult:FireClient(session.player,ok,reason,amount)
	end)
	action("BuyRequest",Shops.buy)
	action("EquipLassoRequest",Shops.equip)
	action("EquipRequest",Inventory.equip)
	action("BestRequest",Inventory.best)
	action("FavoriteRequest",Inventory.favorite)
	action("SellRequest",Inventory.sell)
	task.spawn(function()
		while task.wait(.5) do
			local now = workspace:GetServerTimeNow()
			for _, session in sessions do
				if data.closing then return end
				if not data:step(session.ticket) then
					session.player:Kick(S.DataError)
					task.spawn(leave,session.player)
				else
					local earned = Economy.tick(session,now)
					local p = session.profile
					if earned>0 then events.Balance:FireClient(session.player,p.cash) end
					if Quest.tick(session,now,earned) then
						events.Progress:FireClient(session.player,p.quests,p.tutorialStep)
					end
				end
			end
		end
	end)
	listen("TrainRequest", .12, function(session, now)
		local ok, reason, gain = Training.try(session, now)
		events.TrainResult:FireClient(session.player, ok, reason, gain)
		if ok then
			Quest.add(session.profile,"Train",1,now)
			send(session)
		end
	end)
	listen("CaptureRequest", .12, function(session, now, id, direction)
		local success, reason, record, dice = Capture.try(session, id, direction, now)
		events.CaptureResult:FireClient(session.player, HttpService:GenerateGUID(false), success, reason, record, dice)
		if success then
			Quest.add(session.profile,"Capture",1,now)
			send(session)
		end
	end)
	game:BindToClose(function()
		if not data:shutdown() then warn("Encerramento sem confirmação de todos os perfis") end
	end)
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(leave)
	for _, player in Players:GetPlayers() do task.spawn(join, player) end
end

return service
