local RS = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.UI)
local player = game.Players.LocalPlayer
local ctx = {
	player = player, strings = require(RS.Shared.Strings), root = UI.root(player),
	remotes = RS:WaitForChild("Remotes"), changed = Instance.new("BindableEvent"),
	profile = nil, plotId = nil, setAim = nil, reveal = nil, inventory = nil, closeMenu = nil, refreshShop = nil, nearAction = false,
	mode = Instance.new("BindableEvent"), aiming = false, busy = false,
}
local notice = UI.box(ctx.root, "Notice", UDim2.fromOffset(390, 42), UDim2.new(.5,0,0,74), UI.ink, Vector2.new(.5,0))
notice.ZIndex = 30
notice.Visible = false
local label = UI.label(notice, "Text", "", UDim2.fromScale(1,1), UDim2.new(), 16)
local serial = 0
function ctx.notify(message, color)
	serial += 1
	local token = serial
	notice.Position = if ctx.busy then UDim2.new(.5,0,0,10) else UDim2.new(.5,0,0,74)
	notice.Visible = true
	label.Text = message
	label.TextColor3 = color or UI.cream
	task.delay(2.3, function()
		if serial == token then notice.Visible = false end
	end)
end
function ctx.tool()
	local char = player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	return if tool and tool:GetAttribute("LassoId") then tool else nil
end
function ctx.equip()
	local char = player.Character
	local human = char and char:FindFirstChildOfClass("Humanoid")
	local bag = player:FindFirstChild("Backpack")
	if bag and human and not ctx.tool() then
		for _, obj in bag:GetChildren() do
			if obj:IsA("Tool") and obj:GetAttribute("LassoId") then
				human:EquipTool(obj)
				break
			end
		end
	end
	return ctx.tool()
end
ctx.remotes:WaitForChild("State").OnClientEvent:Connect(function(state, plotId, offline)
	if not ctx.profile and offline and offline>0 then
		ctx.notify(string.format(ctx.strings.Offline,offline),UI.mint)
	end
	ctx.profile = state
	ctx.plotId = plotId
	ctx.changed:Fire(state)
end)
ctx.remotes:WaitForChild("RequestState"):FireServer()
return ctx
