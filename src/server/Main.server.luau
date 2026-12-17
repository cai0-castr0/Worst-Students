--!strict
-- Ponto de entrada do servidor: controla o ciclo lobby -> partida -> fim.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage.Shared.Config)

print("[Worst-Students] Servidor iniciado")

-- TODO: sortear o Professor, distribuir os Alunos e iniciar a rodada.
while true do
	task.wait(Config.LOBBY_DURATION)
	print(`[Worst-Students] Jogadores no lobby: {#Players:GetPlayers()}`)
end
