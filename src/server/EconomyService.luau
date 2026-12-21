local Stats = require(game.ReplicatedStorage.Shared.AnimalStats)
local config = require(game.ReplicatedStorage.Configs.Economy)
local Economy = {}
function Economy.rate(p)
	local sum = 0
	for _,a in p.animals do
		if a.slot then sum += Stats.income(a) end
	end
	return sum
end
function Economy.offline(p,now)
	if p.lastSeen==0 then return 0 end
	local seconds = math.clamp(now-p.lastSeen,0,config.OfflineSeconds)
	return math.floor(Economy.rate(p)*seconds*config.OfflineShare)
end
function Economy.tick(session,now)
	local seconds = math.floor(now-session.lastTick)
	if seconds<1 then return 0 end
	session.lastTick += seconds
	local earned = seconds * Economy.rate(session.profile)
	session.profile.cash += earned
	return earned
end
return Economy
