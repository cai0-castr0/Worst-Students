--!strict
-- Estados da rodada e nomes dos atributos usados para replicar o estado.
-- O servidor grava os atributos em ReplicatedStorage; o cliente só lê.
local RoundState = {
	Waiting = "Waiting", -- aguardando jogadores suficientes
	Intermission = "Intermission", -- contagem regressiva antes da aula
	Playing = "Playing", -- aula em andamento
	Ending = "Ending", -- mostrando o resultado

	ATTR_STATE = "RoundState",
	ATTR_TIME_LEFT = "RoundTimeLeft",
	ATTR_WINNER = "RoundWinner",
}

return RoundState
