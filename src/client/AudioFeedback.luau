local AudioFeedback = {}
local started = false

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

	local pending
	local function enabled()
		local settings = ctx.profile and ctx.profile.settings
		return settings and not settings.Muted and player.IsReady
	end

	local function stop()
		if pending then
			task.cancel(pending)
			pending = nil
		end
		player:Stop()
	end

	-- O resultado mais recente substitui a sequência anterior.
	local function play(note)
		stop()
		if not enabled() then return end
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
				player:Stop()
			end)
		end
	end

	ctx.changed.Event:Connect(function()
		if not enabled() then stop() end
	end)
	ctx.remotes.ActionResult.OnClientEvent:Connect(function(ok)
		if ok == true then play(action) end
	end)
	ctx.remotes.TrainResult.OnClientEvent:Connect(function(ok)
		if ok == true then play(train) end
	end)
	ctx.remotes.CaptureResult.OnClientEvent:Connect(function(_, success)
		if success == true then play(capture) end
	end)
end

return AudioFeedback
