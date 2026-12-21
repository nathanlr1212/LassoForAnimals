-- As listas seguem a raridade da espécie, do comum ao lendário.
local weights = {50,25,15,8,2}
local base = {1,3,7,15,40}
local function species(multiplier, names)
	local entries = {}
	for i,id in names do
		entries[i] = {id=id,weight=weights[i],income=base[i]*multiplier,rarity=i}
	end
	return entries
end
return {
	Count=10, ExtraCount=6, Scale=1.85, Speed={5.5,9.5}, Respawn={.65,1.8},
	Farm = species(1,{"Chicken","Pig","Sheep","Cow","Horse"}),
	Desert = species(4,{"Lizard","Scorpion","Fennec","Camel","Cobra"}),
	Haunted = species(12,{"Bat","GhostCat","Raven","Wolf","SpectralHorse"}),
	Robotic = species(35,{"RobotMouse","RobotCat","RobotDog","MechSpider","RobotDragon"}),
	Jungle = species(100,{"Toucan","Monkey","Gorilla","Panther","Tiger"}),
	Sakura = species(300,{"Koi","Panda","Crane","Kitsune","EasternDragon"}),
	Ocean = species(900,{"Crab","Octopus","Dolphin","Shark","Whale"}),
	Snow = species(2700,{"Penguin","Seal","Reindeer","PolarBear","Mammoth"}),
}
