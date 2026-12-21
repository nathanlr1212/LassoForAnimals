local ctx = require(script.Parent.GameContext)
local UI = require(script.Parent.UI)
local S = ctx.strings
local D,U = UDim2.fromOffset,UDim2.new
local sound = game:GetService("SoundService")
local output = UI.new(sound,"AudioDeviceOutput",{Name="RanchOutput"})
local player = UI.new(sound,"AudioPlayer",{
	Name="RanchFeedback", Asset="rbxasset://sounds/volume_slider.ogg", Volume=.17,
})
UI.new(player,"Wire",{SourceInstance=player,TargetInstance=output})
local function feedback(ok)
	if not ok or not player.IsReady or not ctx.profile or ctx.profile.settings.Muted then return end
	player.PlaybackSpeed = 1.3
	player.TimePosition = 0
	player:Play()
end
ctx.remotes.ActionResult.OnClientEvent:Connect(feedback)
ctx.remotes.TrainResult.OnClientEvent:Connect(feedback)
ctx.remotes.CaptureResult.OnClientEvent:Connect(function(_,ok) feedback(ok) end)

local menu
local function close()
	if not menu then return end
	menu:Destroy()
	menu = nil
	ctx.busy = false
end
local function refresh()
	if not ctx.profile or not menu then return end
	for key in S.Options do
		local button = menu:FindFirstChild(key)
		if button then
			button.Text = ctx.profile.settings[key] and S.Yes or S.No
			button.BackgroundColor3 = ctx.profile.settings[key] and UI.mint or UI.cream
		end
	end
end
local button = UI.button(ctx.root,"Settings",S.Settings,D(175,40),U(1,-189,0,149),UI.cream,function()
	if ctx.busy or ctx.aiming or not ctx.profile then return end
	ctx.busy,ctx.closeMenu = true,close
	menu = UI.modal(ctx.root,"Preferences",490,305)
	UI.label(menu,"Title",S.Settings,D(320,44),D(20,9),25,UI.gold,true)
	UI.button(menu,"Close","×",D(43,40),D(428,11),UI.cream,close)
	for i,key in {"Muted","LowGraphics","ReducedMotion","LargeAim"} do
		local y = 64+(i-1)*58
		UI.label(menu,"Option",S.Options[key],D(294,41),D(21,y),18,nil,true)
		UI.button(menu,key,"",D(123,41),D(344,y),UI.cream,function()
			ctx.remotes.SettingsRequest:FireServer(key,not ctx.profile.settings[key])
		end)
	end
	refresh()
end)
ctx.mode.Event:Connect(function() button.Visible = not ctx.aiming end)
ctx.changed.Event:Connect(refresh)
return true
