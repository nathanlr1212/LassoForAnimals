local rules = require(game.ReplicatedStorage.Configs.Events)
local Quest = {}
function Quest.daily(p,now)
	local day = math.floor(now/86400)
	if p.quests.day~=day then
		p.quests = {day=day,Capture=0,Train=0,Earn=0,seconds=0,claimed={}}
	end
	return p.quests
end
function Quest.add(p,id,amount,now)
	local daily = Quest.daily(p,now)
	if id=="Capture" or id=="Train" or id=="Earn" then daily[id]+=amount end
	if amount>0 and rules.Steps[p.tutorialStep]==id then p.tutorialStep+=1 end
end
function Quest.tick(session,now,earned)
	local p = session.profile
	local today = Quest.daily(p,now)
	local delta = math.floor(now-session.lastPlay)
	if delta<1 then return false end
	session.lastPlay+=delta
	local prev = math.floor(today.seconds/5)
	today.seconds+=math.min(delta,math.floor(now%86400)+1)
	if earned>0 then Quest.add(p,"Earn",earned,now) end
	return prev~=math.floor(today.seconds/5) or earned>0
end
return Quest
