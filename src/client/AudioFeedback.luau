local Audio = {}
-- Timbre, inicio em ms, velocidade, volume em %, duracao em ms.
local score = {
	Tap = "K0:1.85:5:48",
	Open = "K0:1.4:7:65 B42:1.5:8:110",
	Close = "B0:1.2:7:70 K50:1:6:65",
	Page = "W0:2.5:9:85 K42:1.8:6:44",
	Aim = "W0:1.65:14:150 K88:1.6:9:55",
	Lower = "W0:1.16:10:155 K110:.9:6:65",
	Zoom = "K0:2.2:4:40",
	Wind = "W0:1.2:15:180 W145:1.65:13:154",
	Cast = "W0:2.1:24:210 K55:1.35:12:85",
	Miss = "W80:.85:12:230 K240:.72:9:108",
	Capture = "H0:1.7:15:120 B36:1:14:210 B155:1.5:15:260",
	Roll = "K0:1.45:8:70 K90:1.75:7:62 K220:1.32:7:75 K408:1.6:6:85",
	Reveal = "B0:1:12:235 B85:1.25:13:240 B180:1.5:15:330",
	Rare = "W0:1.7:12:190 B0:1:12:240 B80:1.25:14:220 B155:1.5:15:275 B265:2:16:430 B405:2.5:8:255",
	Train = "H0:1.14:21:140 K12:.92:13:95 B45:.75:6:100",
	Bought = "K0:1.55:10:64 B30:1.5:13:170 B125:2:13:240",
	Sold = "B0:2:12:155 B72:1.5:11:170 B152:1.88:14:235",
	Upgrade = "H0:1.2:13:130 B36:.75:12:195 B130:1:13:200 B225:1.5:14:220 B320:2:14:300",
	Rewarded = "B0:1.25:13:230 B110:1.5:14:220 B220:2:14:300 B350:2.5:11:250",
	Equipped = "K0:1:11:80 K72:1.6:12:75 B88:1.25:8:130",
	Stored = "W0:2:9:96 K79:.94:9:90",
	Best = "K0:1:8:75 K62:1.4:8:68 B111:1.5:11:180",
	Liked = "B0:1.5:10:170 B75:1.88:11:190",
	Unliked = "B0:1.5:8:105 B65:1.12:8:155",
	Denied = "K0:.88:10:90 B36:.7:7:125 B132:.56:7:130",
	Home = "W0:1.5:11:175 B100:.94:8:160 B191:1.25:10:220",
	Welcome = "B0:.75:9:250 B135:1:11:260 B280:1.25:10:280 B430:1.5:11:350",
}
local files = {B="volume_slider.ogg", W="action_falling.ogg", K="action_footsteps_plastic.mp3", H="action_jump_land.mp3"}
local buttons = {Close="Close",Cancel="Close",Bag="Open",Index="Open",Quests="Open",Settings="Open",Shops="Open",
	Previous="Page",Next="Page",Sort="Page",Filter="Page",Home="Home",Skip="Tap",
	Cast=false,ZoomIn=false,ZoomOut=false,Action=false,Train=false}
local clips = {}
local context
local gain = {B=1, W=10, K=3, H=3}
local pools, last = {}, {}
local generation = 0
local function enabled()
	return context and context.profile and not context.profile.settings.Muted
end
local function silence()
	generation += 1
	for _,clip in clips do clip:Stop() end
	for _,pool in pools do
		for _,player in pool do player:Stop() end
	end
end
local function note(key, speed, volume, duration, token)
	if token ~= generation or not enabled() then return end
	local pool = pools[key]
	local player = table.remove(pool,1)
	table.insert(pool,player)
	if not player.IsReady then return end
	player:Stop()
	player.PlaybackSpeed = speed
	player.Volume = volume * gain[key] / 100
	player.TimePosition = 0
	player:Play()
	local serial = (player:GetAttribute("Voice") or 0)+1
	player:SetAttribute("Voice",serial)
	task.delay(duration/1000,function()
		if player:GetAttribute("Voice")==serial then player:Stop() end
	end)
end
function Audio.play(name)
	if not enabled() or not score[name] then return end
	local now = os.clock()
	if now-(last[name] or -1)<(if name=="Denied" then .38 else .065) then return end
	last[name]=now
	local clip=clips[name]
	if clip and clip.IsReady then
		clip:Stop()
		clip.TimePosition=0
		clip:Play()
		return
	end
	for key,delay,speed,vol,duration in score[name]:gmatch("(%u)(%d+):([%d.]+):(%d+):(%d+)") do
		task.delay(tonumber(delay)/1000,note,key,tonumber(speed),tonumber(vol),tonumber(duration),generation)
	end
end
function Audio.start(ctx)
	if context then return end
	context=ctx
	local sound=game:GetService("SoundService")
	local output=Instance.new("AudioDeviceOutput")
	output.Name="RanchOutput"
	output.Parent=sound
	local function createPlayer(name,asset,volume)
		local player=Instance.new("AudioPlayer")
		player.Name="Ranch_"..name
		player.Asset=asset
		player.Volume=volume
		player.Parent=sound
		local wire=Instance.new("Wire")
		wire.SourceInstance=player
		wire.TargetInstance=output
		wire.Parent=player
		return player
	end
	for key,file in files do
		pools[key]={}
		for i=1,(if key=="B" then 4 else 2) do
			table.insert(pools[key],createPlayer(key..i,"rbxasset://sounds/"..file,0))
		end
	end
	-- IDs de audio autorizados no Roblox. Sem ID ou durante a carga, usar a partitura.
	for name in score do
		local id=script:GetAttribute("SFX_"..name)
		if type(id)=="string" and id:match("^[1-9]%d*$") then
			clips[name]=createPlayer(name,"rbxassetid://"..id,if name=="Tap" or name=="Zoom" then .12 else .28)
		end
	end
	local function bind(obj)
		if not obj:IsA("GuiButton") then return end
		obj.Activated:Connect(function()
			local cue=buttons[obj.Name]
			if cue~=false then Audio.play(cue or "Tap") end
		end)
	end
	ctx.root.DescendantAdded:Connect(bind)
	for _,obj in ctx.root:GetDescendants() do bind(obj) end
	local muted, joined=false,false
	local function update()
		if not ctx.profile then return end
		local off=ctx.profile.settings.Muted
		if off and not muted then silence() end
		if muted and not off then Audio.play("Open") end
		muted=off
		if not joined then
			joined=true
			local token=generation
			task.delay(.65,function() if generation==token then Audio.play("Welcome") end end)
		end
	end
	ctx.changed.Event:Connect(update)
	update()
	ctx.mode.Event:Connect(function() Audio.play(if ctx.aiming then "Aim" else "Lower") end)
	ctx.remotes.ActionResult.OnClientEvent:Connect(function(ok,reason)
		Audio.play(if ok then (if reason=="Switched" then "Equipped" elseif score[reason] then reason else "Tap") else "Denied")
	end)
	ctx.remotes.TrainResult.OnClientEvent:Connect(function(ok)
		if ok then Audio.play("Train") end
	end)
	ctx.remotes.CaptureResult.OnClientEvent:Connect(function(_,ok)
		Audio.play(if ok then "Capture" else "Miss")
	end)
end
return Audio
