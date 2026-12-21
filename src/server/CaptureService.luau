local RS = game:GetService("ReplicatedStorage")
local Luck = require(script.Parent.LuckService)
local Lassos = require(RS.Configs.Lassos)
local Aim = require(RS.Shared.Aim)
local Range = require(RS.Shared.Range)
local Query = require(RS.Shared.MapQuery)
local Profiles = require(script.Parent.Profiles)
local Spawn = require(script.Parent.AnimalSpawnService)
local Capture = {}

-- Não fazer chamadas que suspendam a execução entre a reserva e o consumo.
function Capture.commit(session, item, now, roll, consume)
	if item.reserved then return false, "Gone" end
	item.reserved = true
	local ok, record, dice = pcall(roll, item, session.profile)
	if not ok or not record or not consume(item, now) then
		item.reserved = nil
		return false, "Gone"
	end
	local profile = session.profile
	table.insert(profile.animals, record)
	profile.discoveredSpecies[item.speciesId] = true
	return true, "Caught", record, dice
end

function Capture.try(session, id, direction, now)
	if type(id) ~= "string" or #id > 64 or not Aim.validDirection(direction) then return false, "Miss" end
	local character = session.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 or not Aim.onDeck(root.Position) then
		return false, "Zone"
	end
	local p = session.profile
	if not session.tool or session.tool.Parent ~= character or session.tool:GetAttribute("LassoId") ~= p.equippedLasso then
		return false, "NoTool"
	end
	if now < session.nextThrow then return false, "Wait" end
	local item = Spawn.get(id, now)
	if not item or item.reserved then return false, "Gone" end
	if item.z > Range.toZ(p.range) then return false, "TooFar" end
	if Profiles.stored(p) >= p.inventoryCapacity then return false, "Full" end
	session.nextThrow = now + Lassos.Items[p.equippedLasso].cooldown
	local origin = Aim.origin(root.Position)
	local delta = Spawn.position(item, now).Position - origin
	local radius = math.min(item.box.Size.Y, item.box.Size.Z) * .5 + 1
	if not Aim.aligned(direction, delta, radius) then return false, "Miss" end
	local params = Query.sightParams(workspace.GeneratedMap.LassoWorld, character)
	local hit = workspace:Raycast(origin, delta, params)
	if hit and hit.Instance ~= item.box then return false, "Blocked" end
	return Capture.commit(session, item, now, Luck.roll, Spawn.remove)
end

return Capture
