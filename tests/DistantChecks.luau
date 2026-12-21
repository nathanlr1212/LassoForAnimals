-- Cole na Command Bar do cliente em Play com a mira ativa, no limite do mirante.
local world = workspace.GeneratedMap.LassoWorld
local proxy = workspace:WaitForChild("DistantView",5)
assert(proxy, "Entre na mira antes deste teste")
local cam = workspace.CurrentCamera
local points, errorPixels = 0,0
for _,id in {"Robotic","Jungle","Sakura","Ocean","Snow"} do
	local source, projected = world.Road[id],proxy[id]
	for _,x in {-1,1} do
		for _,z in {-1,1} do
			local function screen(part)
				local v = cam:WorldToViewportPoint(part.Position+part.Size*Vector3.new(x,1,z)*.5)
				return Vector2.new(v.X,v.Y)
			end
			errorPixels = math.max(errorPixels,(screen(source)-screen(projected)).Magnitude)
			points+=1
		end
	end
end
for _,p in proxy:GetChildren() do
	assert(not p.CanCollide and not p.CanQuery and not p.CanTouch)
end
assert(errorPixels<1)
print("Pontos conferidos",points,"Erro máximo em pixels",errorPixels)
