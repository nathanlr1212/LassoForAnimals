-- Colar na Command Bar do cliente em Play assim que o avatar aparecer, sem girar a câmera.
local player = game:GetService("Players").LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local world = workspace.GeneratedMap:WaitForChild("LassoWorld", 10)
assert(world and world:WaitForChild("Road", 10), "A pista ainda não replicou")
local params = require(game:GetService("ReplicatedStorage").Shared.MapQuery).sightParams(world, character)
-- Animais em movimento não fazem parte do teste dos pisos estáticos.
params.IncludeInstances = {world}
assert(workspace.StreamingEnabled)
assert(root.Position.Z < -195 and math.abs(root.Position.X) < 25, "Spawn inesperado")
assert(root.CFrame.LookVector.Z > .9, "Avatar não olha para +Z")
assert(workspace.CurrentCamera.CFrame.LookVector.Z > .9, "Câmera não olha para +Z")
local eye = Vector3.new(0, 65, -1)
local names = { "Farm", "Desert", "Haunted", "Robotic", "Jungle", "Sakura", "Ocean", "Snow" }
for i, name in names do
	local target = Vector3.new(0, -1, 170 + (i - 1) * 300)
	local hit = workspace:Raycast(eye, target - eye, params)
	assert(hit and hit.Instance == world.Road[name], "Segmento não atingido: " .. name)
end
print("Spawn e câmera +Z. Oito pisos alcançados pelo raycast do cliente.")
