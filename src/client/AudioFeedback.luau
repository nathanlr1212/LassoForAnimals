local AudioFeedback = {}
local started = false

-- Preencher com IDs autorizados para a experiência após a importação.
local assets = {
	Capture = "",
	Train = "",
	Action = "",
}

local action = {volume = .11, speed = 1.08}
local train = {volume = .14, speed = 1.65, duration = .09}
local capture = {volume = .16, speed = 1.15, gap = .13}
local finish = {volume = .17, speed = 1.55}

function AudioFeedback.start(ctx)
	if started then return end
	started = true

	local sound = game:GetService("SoundService")
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "RanchOutput"
	output.Parent = sound
	local player = Instance.new("AudioPlayer")
	player.Name = "RanchFeedback"
	player.Asset = "rbxasset://sounds/volume_slider.ogg"
	player.Parent = sound
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = output
	wire.Parent = player

	local custom = {}
	for name, id in assets do
		if string.match(id, "^[1-9]%d*$") then
			local clip = Instance.new("AudioPlayer")
			clip.Name = "Ranch" .. name
			clip.Asset = "rbxassetid://" .. id
			clip.Parent = sound
			local link = Instance.new("Wire")
			link.SourceInstance = clip
			link.TargetInstance = output
			link.Parent = clip
			custom[name] = clip
		end
	end

	local active = player
	local pending
	local function enabled()
		local settings = ctx.profile and ctx.profile.settings
		return settings and not settings.Muted
	end

	local function stop()
		if pending then
			task.cancel(pending)
			pending = nil
		end
		active:Stop()
	end

	-- O resultado mais recente substitui a sequência anterior.
	local function play(note, clip)
		stop()
		if not enabled() then return end
		if clip and clip.IsReady then
			active = clip
			clip.Volume = .38
			clip.TimePosition = 0
			clip:Play()
			return
		end
		if not player.IsReady then return end
		active = player
		player.Volume = note.volume
		player.PlaybackSpeed = note.speed
		player.TimePosition = 0
		player:Play()
		if note == capture then
			pending = task.delay(capture.gap, function()
				pending = nil
				play(finish)
			end)
		elseif note.duration then
			pending = task.delay(note.duration, function()
				pending = nil
				active:Stop()
			end)
		end
	end

	ctx.changed.Event:Connect(function()
		if not enabled() then stop() end
	end)
	ctx.remotes.ActionResult.OnClientEvent:Connect(function(ok)
		if ok == true then play(action, custom.Action) end
	end)
	ctx.remotes.TrainResult.OnClientEvent:Connect(function(ok)
		if ok == true then play(train, custom.Train) end
	end)
	ctx.remotes.CaptureResult.OnClientEvent:Connect(function(_, success)
		if success == true then play(capture, custom.Capture) end
	end)
end

return AudioFeedback
