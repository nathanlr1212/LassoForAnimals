-- Executar no servidor em Play, com a pista livre de capturas durante a medição.
local folder=workspace.ActiveAnimals
local cfg=game.ReplicatedStorage.Configs
local animals=require(cfg.Animals)
local regions=require(cfg.Biomes)
local expected=0
for i,region in regions do
 if animals[region.Id] then expected+=if i==1 then animals.Count else animals.ExtraCount end
end
local data={}
local swapped=0
local maxActive=0
local lanes=0
local observed=0
local elapsed=0
while elapsed<33 do
 local seen={}
 local count=0
 for _,m in folder:GetChildren() do
  local z=m:GetAttribute("LaneZ")
  local region=regions[math.floor((z-20)/300)+1]
  assert(region and region.Id==m:GetAttribute("BiomeId") and not seen[z] and math.abs(m.Hitbox.Position.X)<80)
  assert(m.Hitbox.CanQuery and not m.Hitbox.CanCollide and m:GetAttribute("SpeciesId"))
  local old=data[z]
  if not old then lanes+=1 end
  if old then
   if old.name~=m.Name then
    assert(old.speed*m:GetAttribute("Speed")<0)
    if not old.replaced then
     swapped+=1
     old.replaced=true
    end
   elseif math.abs(m.Hitbox.Position.X-old.x)>0.1 then observed+=1 end
  end
  data[z]={name=m.Name,speed=m:GetAttribute("Speed"),x=m.Hitbox.Position.X,replaced=old and old.replaced}
  count+=1
  seen[z]=true
 end
 maxActive=math.max(maxActive,count)
 if swapped==expected then break end
 elapsed+=task.wait(.22)
end
assert(lanes==expected and maxActive<=expected and swapped==expected and observed>0)
print('Reposições', swapped, 'Máximo simultâneo', maxActive, 'Deslocamentos', observed)
