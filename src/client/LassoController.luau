local RS = game:GetService("ReplicatedStorage")
local guiService = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local UI = require(script.Parent.UI)
local herd = require(script.Parent.AnimalVisual)
local fx = require(script.Parent.RopeVisual)
local aim = require(RS.Shared.Aim)
local range = require(RS.Shared.Range)
local ctx = require(script.Parent.GameContext)
local player, S = ctx.player, ctx.strings
local D, U, V = UDim2.fromOffset, UDim2.new, Vector3.new
local nav = require(script.Parent:WaitForChild("Navigation"))
local charRoot, focus, previous, charge
local pitch, yaw, fov, pointer = .42, 0, 59, nil
local rightStick = Vector2.zero
local sight = UI.new(player.PlayerGui, "ScreenGui", {
	Name = "Sight", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 6, Enabled = false,
})
local ring = UI.new(sight, "Frame", {
	Name = "Ring", AnchorPoint = Vector2.new(.5,.5), BackgroundTransparency = 1, Size = D(34,34),
})
UI.round(ring, 20, UI.cream)
local dot = UI.round(UI.new(ring, "Frame", {
	Name = "Dot", Size = D(6,6), Position = U(.5,-3,.5,-3), BackgroundColor3 = UI.cream,
}), 3)
local highlight = Instance.new("Highlight")
highlight.Enabled = false
highlight.FillTransparency = .67
highlight.DepthMode = Enum.HighlightDepthMode.Occluded
highlight.Parent = workspace
local info = UI.box(ctx.root, "Target", D(350,41), D(14,12), UI.ink)
info.Visible = false
local tag = UI.label(info, "Hint", S.Choose, UDim2.fromScale(1,1), D(0,0), 16)
local help = UI.label(ctx.root, "AimHelp", S.AimHelp, D(348,30), U(.5,-174,1,-140), 15, UI.cream)
help.TextStrokeTransparency = .25
help.Visible = false
local function setAim(enabled)
	if enabled == ctx.aiming then return end
	if enabled and (ctx.busy or not charRoot or not aim.onDeck(charRoot.Position) or not ctx.equip()) then return end
	local cam = workspace.CurrentCamera
	ctx.aiming = enabled
	sight.Enabled, info.Visible = enabled, enabled
	if enabled then
		previous = {camera = cam, kind = cam.CameraType, fov = cam.FieldOfView, frame = cam.CFrame,
			focus = cam.Focus, mouse = UIS.MouseIconEnabled}
		nav.cancel()
		pointer = nil
		pitch, yaw, fov = .42, 0, 59
		cam.CameraType = Enum.CameraType.Scriptable
		UIS.MouseIconEnabled = false
	elseif previous then
		charge, focus = nil, nil
		highlight.Adornee = nil
		highlight.Enabled = false
		cam.CameraType = previous.kind
		cam.FieldOfView = previous.fov
		cam.CFrame, cam.Focus = previous.frame, previous.focus
		UIS.MouseIconEnabled = previous.mouse
		previous = nil
	end
	ctx.mode:Fire()
end
ctx.setAim = setAim
local function startWalk()
	if nav.route then nav.cancel() else nav.to(0,-.85) end
end
local action = UI.button(ctx.root,"Action", S.LookoutRoute, D(205,46), U(.5,-102,1,-107), UI.gold, function()
	if nav.route then nav.cancel() elseif charRoot and aim.onDeck(charRoot.Position) then
		setAim(not ctx.aiming)
	elseif not ctx.busy then
		startWalk()
	end
end)
local function toggleTool()
	if ctx.busy or ctx.aiming then return end
	local char = player.Character
	local human = char and char:FindFirstChildOfClass("Humanoid")
	if ctx.tool() and human then human:UnequipTools() else ctx.equip() end
end
local gear = UI.button(ctx.root, "Gear", S.EquipRope, D(175,40), U(1,-189,0,98), UI.cream, toggleTool)
local function begin()
	if not ctx.aiming or charge or ctx.busy then return end
	local tool = ctx.tool()
	if not tool then return end
	local token = {}
	charge = token
	require(script.Parent.AudioFeedback).play("Wind")
	fx(tool, player, nil, function() return charge == token end)
end
local function release()
	if not charge then return end
	charge = nil
	local tool = ctx.tool()
	if not tool or not ctx.aiming or not charRoot then return end
	local origin = aim.origin(charRoot.Position)
	local target = focus and focus.model.Hitbox.Position
	require(script.Parent.AudioFeedback).play("Cast")
	if target then
		fx(tool, player, target)
		ctx.remotes.CaptureRequest:FireServer(focus.source.Name, ((focus.frame*focus.offset).Position-origin).Unit)
	else
		local cam = workspace.CurrentCamera
		local p = pointer or cam.ViewportSize/2
		local ray = cam:ViewportPointToRay(p.X,p.Y)
		require(script.Parent.AudioFeedback).play("Miss")
		fx(tool, player, origin + ray.Direction*45)
		ctx.notify(S.Reason.Miss, UI.red)
	end
end
local throw = UI.button(ctx.root,"Cast",S.Throw,D(116,56),U(1,-140,1,-152),UI.mint,function() end)
throw.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then begin() end
end)
throw.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then release() end
end)
local function zoom(delta)
	local nextFov = math.clamp(fov + delta,15,70)
	if fov ~= nextFov then require(script.Parent.AudioFeedback).play("Zoom") end
	fov = nextFov
end
local plus = UI.button(ctx.root,"ZoomIn","+",D(44,44),U(1,-62,.45,-49),UI.cream,function() zoom(-7) end)
local minus = UI.button(ctx.root,"ZoomOut","−",D(44,44),U(1,-62,.45,4),UI.cream,function() zoom(7) end)

local function track(cam, dt)
	if rightStick.Magnitude > .15 then
		yaw = math.clamp(yaw + rightStick.X*dt*1.8, -1.32,1.32)
		pitch = math.clamp(pitch - rightStick.Y*dt*1.15, .02,1.32)
	end
	local gamepad = UIS:GetLastInputType() == Enum.UserInputType.Gamepad1
	if UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then pointer = UIS:GetMouseLocation() end
	local viewport = cam.ViewportSize
	local cursor = if gamepad then viewport/2 else pointer or viewport/2
	if UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then
		local function edge(v) return math.sign(v)*math.clamp((math.abs(v)-.79)*5,0,1) end
		local top = guiService:GetGuiInset().Y
		local vertical = (cursor.Y-top)/math.max(1,viewport.Y-top)
		local rate = dt*fov/59
		yaw = math.clamp(yaw + edge(cursor.X/viewport.X*2-1)*rate*1.4, -1.32,1.32)
		pitch = math.clamp(pitch + edge(vertical*2-1)*rate, .02,1.32)
	end
	local eye = charRoot.Position + V(-4.3,4.75,-3.3)
	local look = V(-math.sin(yaw)*math.cos(pitch), -math.sin(pitch), math.cos(yaw)*math.cos(pitch))
	cam.CFrame = CFrame.lookAt(eye, eye + look)
	cam.Focus = CFrame.new(eye + 90 * look)
	cam.FieldOfView = fov
	ring.Position = D(cursor.X, cursor.Y)
	local big = ctx.profile and ctx.profile.settings.LargeAim
	ring.Size = big and D(52,52) or D(34,34)
	ring.UIStroke.Thickness = big and 4 or 2
	local best = math.huge
	focus = nil
	for _, item in herd.items do
		local pos = (item.frame * item.offset).Position
		local screen, visible = cam:WorldToViewportPoint(pos)
		if not visible then continue end
		local dist = (cursor - Vector2.new(screen.X,screen.Y)).Magnitude
		local size = item.source.Hitbox.Size.Magnitude * viewport.Y / (4 * math.tan(math.rad(fov/2)) * screen.Z)
		if dist < best and dist <= math.clamp(size, UIS.TouchEnabled and 34 or 21, 80) then
			focus, best = item,dist
		end
	end
	local ok = focus and ctx.profile and focus.z <= range.toZ(ctx.profile.range)
	local color = if not focus then UI.cream elseif ok then UI.mint else UI.red
	ring.UIStroke.Color, dot.BackgroundColor3 = color,color
	highlight.Enabled = focus ~= nil
	highlight.Adornee = focus and focus.model or nil
	highlight.FillColor, highlight.OutlineColor = color,color
	tag.TextColor3 = color
	if focus then
		local m = focus.source
		tag.Text = (ok and "✓  " or "×  ")..string.format(S.Requirement, S.Species[m:GetAttribute("SpeciesId")],
			S.Rarities[m:GetAttribute("Rarity")], range.required(focus.z))
	else
		tag.Text = charge and S.Ready or S.Choose
	end
end

UIS.InputBegan:Connect(function(input, processed)
	if processed or ctx.busy then return end
	local kind, key = input.UserInputType, input.KeyCode
	if key == Enum.KeyCode.ButtonY and ctx.inventory then ctx.inventory()
	elseif key == Enum.KeyCode.ButtonX and not ctx.aiming then
		if ctx.nearAction and ctx.equip() then ctx.remotes.TrainRequest:FireServer()
		elseif charRoot and aim.onDeck(charRoot.Position) then setAim(true)
		else startWalk() end
	elseif key == Enum.KeyCode.One then toggleTool()
	elseif kind == Enum.UserInputType.MouseButton2 or key == Enum.KeyCode.ButtonL2 then
		if charRoot and not aim.onDeck(charRoot.Position) then
			ctx.notify(S.Reason.Zone)
		else
			setAim(not ctx.aiming)
		end
	elseif ctx.aiming then
		if kind == Enum.UserInputType.MouseButton1 or key == Enum.KeyCode.ButtonR2 then begin()
		elseif key == Enum.KeyCode.ButtonB then setAim(false)
		elseif key == Enum.KeyCode.ButtonL1 then zoom(6)
		elseif key == Enum.KeyCode.ButtonR1 then zoom(-6)
		elseif kind == Enum.UserInputType.Touch then pointer = Vector2.new(input.Position.X,input.Position.Y) end
	end
end)
UIS.InputChanged:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then rightStick = Vector2.new(input.Position.X,input.Position.Y) end
	if not ctx.aiming or processed then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then zoom(-5 * input.Position.Z)
	elseif input.UserInputType == Enum.UserInputType.Touch then
		pointer = Vector2.new(input.Position.X,input.Position.Y)
		yaw = math.clamp(yaw - input.Delta.X*.004,-1.32,1.32)
		pitch = math.clamp(pitch - input.Delta.Y*.003,.02,1.32)
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then release() end
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then rightStick = Vector2.zero end
end)
ctx.remotes:WaitForChild("CaptureResult").OnClientEvent:Connect(function(_, success, reason, record, dice)
	if success and ctx.reveal then
		ctx.reveal(record, dice)
		return
	end
	local msg = if success then string.format(S.Reason.Caught, S.Species[record.speciesId]) else S.Reason[reason]
	ctx.notify(msg, success and UI.mint or UI.red)
end)
player.CharacterRemoving:Connect(function()
	nav.cancel()
	setAim(false)
end)
RunService:BindToRenderStep("LassoAim",Enum.RenderPriority.Camera.Value+2,function(dt)
	local char = player.Character
	charRoot = char and char:FindFirstChild("HumanoidRootPart")
	local human = char and char:FindFirstChildOfClass("Humanoid")
	local valid = human and human.Health > 0 and charRoot
	local near = valid and aim.onDeck(charRoot.Position)
	if ctx.aiming and (not near or not ctx.tool() or workspace.CurrentCamera ~= previous.camera) then setAim(false) end
	if ctx.aiming then track(workspace.CurrentCamera,dt) end
	gear.Visible = not ctx.aiming and not ctx.busy
	gear.Text = ctx.tool() and S.StowRope or S.EquipRope
	action.Text = if ctx.aiming then S.LeaveAim elseif nav.route then S.StopRoute elseif near then S.Aim else S.LookoutRoute
	action.Position = if ctx.aiming then U(1,-222,1,-75) else U(.5,-102,1,-107)
	action.Visible = not not valid and not ctx.busy and not ctx.nearAction
	help.Visible = not not (near and not ctx.aiming and not ctx.busy and not UIS.TouchEnabled)
	throw.Visible = ctx.aiming and UIS.TouchEnabled
	plus.Visible, minus.Visible = throw.Visible,throw.Visible
end)
return true
