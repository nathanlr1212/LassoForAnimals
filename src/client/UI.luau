-- Componentes compartilhados. As posições usam a área segura e uma escala única.
local UI = {}
local color = Color3.fromHex
UI.ink = color("18303a")
UI.deep = color("10252c")
UI.cream = color("fff3d5")
UI.gold = color("ffc75c")
UI.mint = color("84edba")
UI.red = color("ff8275")
UI.muted = color("c4dcd6")
UI.teal = color("27525a")
UI.rarity = { UI.cream, UI.mint, color("89cfff"), color("dcb2ff"), UI.gold }

function UI.new(parent, kind, props)
	local obj = Instance.new(kind)
	for k, v in props do obj[k] = v end
	obj.Parent = parent
	return obj
end

function UI.round(obj, radius, line)
	UI.new(obj, "UICorner", { CornerRadius = UDim.new(0, radius or 14) })
	if line then
		UI.new(obj, "UIStroke", { Thickness = 2, Color = line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	end
	return obj
end

function UI.box(parent, name, size, pos, bg, anchor)
	return UI.round(UI.new(parent, "Frame", {
		Name = name, BackgroundColor3 = bg or UI.ink, BorderSizePixel = 0,
		Size = size, Position = pos, AnchorPoint = anchor or Vector2.zero,
	}), 15, UI.deep)
end

function UI.label(parent, name, text, size, pos, px, ink, left)
	return UI.new(parent, "TextLabel", {
		Name = name, Text = text, TextColor3 = ink or UI.cream, TextSize = px or 17,
		Size = size, Position = pos, Font = Enum.Font.GothamBold,
		TextXAlignment = left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

function UI.button(parent, name, text, size, pos, fill, callback)
	local btn = UI.round(UI.new(parent, "TextButton", {
		Name = name, Size = size, Position = pos, Text = text, TextColor3 = UI.deep,
		Font = Enum.Font.GothamBold, TextSize = 17, BackgroundColor3 = fill or UI.gold,
		BorderSizePixel = 0, Selectable = true,
	}), 12, UI.deep)
	btn.Activated:Connect(callback)
	return btn
end

function UI.root(player)
	local gui = UI.new(player.PlayerGui, "ScreenGui", {
		Name = "Ranch", ResetOnSpawn = false, DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = UI.new(gui, "Frame", {Name = "Safe", BackgroundTransparency = 1})
	local scale = UI.new(root, "UIScale", {})
	local function resize()
		local s = gui.AbsoluteSize
		local k = math.clamp(math.min(s.X / 980, s.Y / 610), .66, 1.2)
		scale.Scale = k
		root.Size = UDim2.fromScale(1/k, 1/k)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	return root
end

function UI.modal(root,name,w,h)
	local panel = UI.box(root,name,UDim2.fromOffset(w,h),UDim2.fromScale(.5,.5),UI.ink,Vector2.new(.5,.5))
	panel.ZIndex=20
	panel.Active=true
	local scale = UI.new(panel,"UIScale",{})
	local function resize()
		local s = root.AbsoluteSize
		scale.Scale = math.min(1.2, (s.X-16)/w/root.UIScale.Scale, (s.Y-16)/h/root.UIScale.Scale)
	end
	local connection = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	panel.Destroying:Connect(function() connection:Disconnect() end)
	resize()
	return panel
end
return UI
