--!strict
-- A geração não suspende a execução e termina antes da entrada dos jogadores.
local farmLibrary = require(script.Parent.FarmLibrary)
local mapGenerator = require(script.Parent.MapGenerator)
farmLibrary.install()
mapGenerator.generate()
require(script.Parent.AnimalSpawnService).start()
require(script.Parent.GameService).start()
