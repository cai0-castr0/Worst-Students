--!strict
-- Configurações gerais da partida. Ajuste os valores aqui durante os testes.
local Config = {
	MIN_PLAYERS = 2,
	MAX_PLAYERS = 6,
	ROUND_DURATION = 180, -- segundos
	LOBBY_DURATION = 20, -- segundos antes de começar
	ENDING_DURATION = 8, -- segundos mostrando o resultado
	MAX_STRIKES = 3, -- vezes que um aluno pode ser pego antes de ir pra diretoria
	TASK_GOAL = 6, -- bolinhas de papel necessárias para os alunos vencerem
	TASK_DURATION = 3,
	CATCH_DISTANCE = 50,
	CATCH_VIEW_DOT = 0.5,
}

return Config
