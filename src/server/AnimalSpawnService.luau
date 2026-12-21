local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local trajectory = require(RS.Shared.Trajectory)
local animals = require(RS.Configs.Animals)
local regions = require(RS.Configs.Biomes)
local service = {}
local active, lanes, models = {}, {}, {}
local random = Random.new()

local function draw(pool)
	local total = 0
	for _, species in pool do total += species.weight end
	local roll = random:NextNumber() * total
	for _, species in pool do
		roll -= species.weight
		if roll < 0 then return species end
	end
	return pool[#pool]
end

function service.position(item, now)
	return trajectory.at(item.start, item.speed, item.z, now) * item.offset
end

function service.get(id, now)
	local item = active[id]
	if item and now < item.finish then return item end
	return nil
end

local function spawnAt(lane, now, initial)
	local species = draw(animals[lane.region])
	local scale = lane.scale
	local source = models[species.id]
	local speed = random:NextNumber(table.unpack(animals.Speed)) * lane.direction
	local duration = trajectory.duration(speed)
	local start = now - (initial and random:NextNumber(.07, .88) * duration or 0)
	local id = HttpService:GenerateGUID(false)
	local model = Instance.new("Model")
	model.Name = id
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local box = Instance.new("Part")
	box.Name = "Hitbox"
	box.Transparency = 1
	box.Anchored = true
	box.CanCollide = false
	box.CanTouch = false
	box.CastShadow = false
	box.Size = source.Hitbox.Size * scale
	box.Parent = model
	model.PrimaryPart = box
	local item = {
		id = id, speciesId = species.id, rarity = species.rarity, biomeId = lane.region,
		start = start, speed = speed, z = lane.z, finish = start + duration,
		offset = CFrame.new(source.Hitbox.Position * scale), box = box,
		lane = lane, model = model,
	}
	box.CFrame = service.position(item, now)
	for key, value in { SpeciesId = species.id, Rarity = species.rarity, BiomeId = item.biomeId,
		Start = start, Speed = speed, LaneZ = lane.z, Finish = item.finish, Offset = item.offset, Scale = scale } do
		model:SetAttribute(key, value)
	end
	lane.current, active[id] = item, item
	model.Parent = workspace.ActiveAnimals
end

function service.remove(item, now)
	if active[item.id] ~= item then return false end
	active[item.id] = nil
	item.lane.current = nil
	item.lane.ready = now + random:NextNumber(table.unpack(animals.Respawn))
	item.lane.direction *= -1
	item.model:Destroy()
	return true
end

function service.start()
	assert(#lanes == 0, "AnimalSpawnService já iniciou")
	local library = Instance.new("Folder")
	library.Name = "AnimalVisuals"
	for index,region in regions do
		local pool = animals[region.Id]
		if not pool then continue end
		for _, species in pool do
			local clone = game.ServerStorage.AnimalModels[species.id]:Clone()
			clone.Hitbox.CanQuery = false
			clone.Parent = library
			models[species.id] = clone
		end
		local count = index==1 and animals.Count or animals.ExtraCount
		local step = (region.EndZ - region.StartZ) / count
		for i = 1,count do
			table.insert(lanes,{
				direction = i%2==0 and 1 or -1, z = region.StartZ+(i-.5)*step,
				region = region.Id, scale = math.min(3.4,animals.Scale+(index-1)*.46),
			})
		end
	end
	library.Parent = RS
	local now = workspace:GetServerTimeNow()
	for _,lane in lanes do spawnAt(lane,now,true) end
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 / 12 then return end
		elapsed %= 1 / 12
		local time = workspace:GetServerTimeNow()
		for _, lane in lanes do
			local item = lane.current
			if not item then
				if time >= lane.ready then spawnAt(lane, time, false) end
			elseif time >= item.finish then
				service.remove(item, time)
			else
				item.box.CFrame = service.position(item, time)
			end
		end
	end)
end

return service
