--!strict
-- Todas as coordenadas estão em studs. O topo e a pista indicam a face superior.
return table.freeze({
	Hill = { HalfWidth = 160, BackZ = -240, FrontZ = 0, Top = 60, CorridorHalfWidth = 25 },
	Deck = { Width = 200, Depth = 20 },
	SpawnZ = -222,
	Plot = { CenterX = 95, Rows = { -65, -130, -195 }, Width = 110, Depth = 55 },
	Road = { HalfWidth = 80, StartZ = 20, Length = 300, SurfaceY = 0, CrossingX = 75 },
	Shops = {
		{ Id = "Lassos", X = 32, Z = -162.5, Color = "d84932" },
		{ Id = "Upgrades", X = -32, Z = -97.5, Color = "2979b5" },
		{ Id = "Sell", X = 32, Z = -32.5, Color = "098774" },
	},
})
