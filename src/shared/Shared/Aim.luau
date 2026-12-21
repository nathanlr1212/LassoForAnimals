--!strict
local map = require(script.Parent.Parent.Configs.Map)
local Aim = {}
function Aim.onDeck(pos: Vector3): boolean
	return math.abs(pos.X) <= map.Deck.Width / 2 and pos.Z >= -map.Deck.Depth
		and pos.Z <= 0 and pos.Y >= map.Hill.Top and pos.Y <= map.Hill.Top + 9
end
function Aim.origin(pos: Vector3): Vector3
	return Vector3.new(pos.X - 1.5, pos.Y + 2.5, math.min(-.35, pos.Z + .5))
end
function Aim.validDirection(v: any): boolean
	return typeof(v) == "Vector3" and math.abs(v.Magnitude - 1) < .005 and v.Z > 0
end
function Aim.aligned(direction: Vector3, displacement: Vector3, radius: number): boolean
	return direction:Dot(displacement) > 0 and direction:Cross(displacement).Magnitude <= radius
end
return table.freeze(Aim)
