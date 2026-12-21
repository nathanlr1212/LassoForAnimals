-- Cronograma UTC, igual em todos os servidores. O bônus vale durante 5 de cada 15 minutos.
local cfg = {
	Interval = 900, Duration = 300, Order = {"Luck","Training","Mutations"},
	Daily = {
		{id="Capture",target=3,amount=250}, {id="Train",target=10,amount=200},
		{id="Earn",target=500,amount=300}, {id="Time5",target=300,amount=150},
		{id="Time15",target=900,amount=500}, {id="Time30",target=1800,amount=1200},
	},
	Collection = {1000,4000,12000,35000,100000,300000,900000,2700000},
	Steps = {"Capture","Equip","Earn","Train","Buy"},
}
function cfg.current(now)
	local turn = math.floor(now/cfg.Interval)
	local start = turn*cfg.Interval
	if now<start+cfg.Duration then
		return cfg.Order[turn%#cfg.Order+1],start+cfg.Duration
	end
	return nil,start+cfg.Interval
end
return cfg
