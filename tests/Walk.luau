-- Colar na Command Bar do cliente em Play. Não usar o controle de movimento durante o teste.
local character = game:GetService("Players").LocalPlayer.Character
local humanoid = character:FindFirstChildOfClass("Humanoid")
local route = {
	{ 0, -195 }, { 58, -195 }, { 0, -195 }, { 0, -130 },
	{ -58, -130 }, { 0, -130 }, { 0, -65 }, { 0, -3 },
}
for i, point in route do
	humanoid:MoveTo(Vector3.new(point[1], 60, point[2]))
	assert(humanoid.MoveToFinished:Wait(), "Passagem bloqueada no ponto " .. i)
end
humanoid:MoveTo(Vector3.new(0, 60, 12))
task.wait(1.3)
humanoid:Move(Vector3.zero)
local pos = character:GetPivot().Position
assert(pos.Y > 60 and pos.Z <= 0 and pos.Z > -2, "Falha na barreira frontal")
print("Percurso completo. Barreira frontal OK.", pos)
