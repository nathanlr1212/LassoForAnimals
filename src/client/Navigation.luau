local ctx = require(script.Parent.GameContext)
local cfg = require(game.ReplicatedStorage.Configs.Map)
local nav = { route = nil }

function nav.cancel()
	local active = nav.route
	nav.route = nil
	if active and active.human.Parent then active.human:Move(Vector3.zero) end
end

function nav.to(x,z,arrive)
	nav.cancel()
	local character = ctx.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local human = character and character:FindFirstChildOfClass("Humanoid")
	if not human or not root then return end
	local job = {human=human}
	nav.route = job
	task.spawn(function()
		local function walk(tx,tz)
			local dest = Vector3.new(tx,60,tz)
			while nav.route == job and root.Parent and human.Health>0 do
				local current = root.Position * Vector3.new(1,0,1) + Vector3.yAxis*60
				local delta = dest-current
				if delta.Magnitude < 1.8 then return true end
				human:MoveTo(current + delta.Unit*math.min(delta.Magnitude,78))
				if not human.MoveToFinished:Wait() then break end
			end
			return false
		end
		local function follow()
			local pos = root.Position
			if pos.Z > -22 then
				if not walk(0,pos.Z) then return end
			elseif math.abs(pos.X)>39 then
				local row = math.clamp(math.round(pos.Z/65),-3,-1)*65
				if not walk(pos.X,row) or not walk(0,row) then return end
			elseif not walk(0,pos.Z) then return end
			if not walk(0,z) then return end
			if x ~= 0 and not walk(x,z) then return end
			if z > -20 then ctx.equip() end
			if arrive then arrive() end
		end
		follow()
		if nav.route == job then nav.route = nil end
	end)
end
function nav.home()
	if not ctx.plotId then
		ctx.notify(ctx.strings.Reason.NoBase)
		return
	end
	local n = ctx.plotId
	local x = if n<=3 then 1 else -1
	nav.to(127*x,cfg.Plot.Rows[(n-1)%3+1])
end
ctx.player.CharacterRemoving:Connect(nav.cancel)
return nav
