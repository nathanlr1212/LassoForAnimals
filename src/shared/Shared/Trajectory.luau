--!strict
local edge = require(script.Parent.Parent.Configs.Map).Road.CrossingX
local Trajectory = {}

function Trajectory.at(start: number, speed: number, z: number, now: number): CFrame
	local step = math.clamp((now - start) * math.abs(speed), 0, edge * 2)
	local sign = math.sign(speed)
	return CFrame.new((step - edge) * sign, 0, z) * CFrame.Angles(0, sign * math.pi / 2, 0)
end

function Trajectory.duration(speed: number): number
	assert(speed ~= 0 and math.abs(speed) < math.huge)
	return edge * 2 / math.abs(speed)
end

return table.freeze(Trajectory)
