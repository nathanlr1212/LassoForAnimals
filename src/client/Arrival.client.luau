--!strict
-- Só posiciona a vista de chegada. O controle normal da câmera continua com o jogador.
local players = game:GetService("Players")
local runService = game:GetService("RunService")
local player = players.LocalPlayer

local function onSpawn(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root or not root:IsA("BasePart") then
		return
	end
	local binding = "LassoArrival"
	runService:BindToRenderStep(binding, Enum.RenderPriority.Camera.Value + 1, function()
		local camera = workspace.CurrentCamera
		if player.Character ~= character then
			runService:UnbindFromRenderStep(binding)
		elseif camera and camera.CameraSubject and camera.CameraSubject:IsDescendantOf(character) then
			runService:UnbindFromRenderStep(binding)
			local focus = root.Position + Vector3.new(0, 1.5, 0)
			camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, 5, -12), focus)
			camera.Focus = CFrame.new(focus)
		end
	end)
end

player.CharacterAdded:Connect(onSpawn)
if player.Character then
	onSpawn(player.Character)
end
