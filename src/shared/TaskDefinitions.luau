--!strict
-- Catálogo compartilhado; o servidor valida e contabiliza cada tarefa.
local Config = require(script.Parent.Config)

return {
	Bolinha = {
		Name = "TarefaBolinha",
		ActionText = "Jogar bolinha de papel",
		ObjectText = "Carteira",
		Duration = Config.TASK_DURATION,
		Points = 1,
	},
	Cola = {
		Name = "TarefaCola",
		ActionText = "Colar na prova",
		ObjectText = "Carteira",
		Duration = 6,
		Points = 2,
	},
	Cadeira = {
		Name = "TarefaCadeira",
		ActionText = "Trocar cadeira do professor",
		ObjectText = "Mesa do professor",
		Duration = 5,
		Points = 3,
	},
}
