local cfg = require(game.ReplicatedStorage.Configs.Training)
local events = require(game.ReplicatedStorage.Configs.Events)
local Training = {}
function Training.gain(session, now)
	if now < (session.nextTrain or 0) then return false, "Wait" end
	local p = session.profile
	local level = cfg.Levels[p.trainingLevel]
	session.nextTrain = now + cfg.Cooldown
	local gain = level.gain*(events.current(now)=="Training" and 2 or 1)
	p.range += gain
	return true, "Trained", gain
end
function Training.try(session, now)
	local plot = session.plot
	local char = session.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local human = char and char:FindFirstChildOfClass("Humanoid")
	if not plot or not root or not human or human.Health <= 0 or plot:GetAttribute("Owner") ~= session.player.UserId then
		return false, "OwnPlot"
	end
	local dummy = plot.TrainingStation:FindFirstChild(cfg.Levels[session.profile.trainingLevel].model)
	if not dummy then return false, "OwnPlot" end
	local target = dummy.Root.TrainingTarget.WorldPosition
	if (root.Position - target).Magnitude > cfg.Distance then return false, "OwnPlot" end
	if not session.tool or session.tool.Parent ~= char then return false, "NoTool" end
	return Training.gain(session, now)
end
return Training
