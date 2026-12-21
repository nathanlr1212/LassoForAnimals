return function(t)
	local path = require(game.ReplicatedStorage.Shared.Trajectory)
	-- Os extremos são saturados e a travessia nunca progride em Z.
	t.test("travessia nos dois sentidos e limites de tempo", function()
		for _, dir in {1, -1} do
			local speed = 10 * dir
			t.expect.equal(path.duration(speed), 15)
			t.expect.equal(path.at(10, speed, 35, 0).Position, Vector3.new(-75 * dir, 0, 35))
			t.expect.equal(path.at(10, speed, 35, 17.5).Position, Vector3.new(0, 0, 35))
			t.expect.equal(path.at(10, speed, 35, 40).Position, Vector3.new(75 * dir, 0, 35))
		end
	end)
	-- Impede trajetórias sem duração finita.
	t.test("recusa velocidade zero", function()
		t.expect.throws(function() path.duration(0) end)
	end)
end
