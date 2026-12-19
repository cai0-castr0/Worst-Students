--!strict
-- Ponto de entrada do servidor: controla o ciclo lobby -> partida -> fim.
local RoundManager = require(script.Parent.RoundManager)

print("[Worst-Students] Servidor iniciado")

-- TODO: sortear o Professor e distribuir os Alunos no início da rodada.
RoundManager.start()
