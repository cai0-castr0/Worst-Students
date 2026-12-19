--!strict
-- Ponto de entrada do servidor: progresso salvo, loja e placar; depois o ciclo lobby -> partida -> fim.
local DataService = require(script.Parent.DataService)
local ProgressService = require(script.Parent.ProgressService)
local ShopService = require(script.Parent.ShopService)
local LeaderboardService = require(script.Parent.LeaderboardService)
local RoundManager = require(script.Parent.RoundManager)

print("[Worst-Students] Servidor iniciado")

DataService.start()
ProgressService.start()
ShopService.start()
RoundManager.start() -- constrói o lobby, onde fica o placar
LeaderboardService.start()
