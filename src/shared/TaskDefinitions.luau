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
}
