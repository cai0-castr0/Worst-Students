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
		Minigame = { Kind = "Sequencia", Length = 4, MaxTime = 9 },
	},
	-- Tarefas exclusivas de mapas (pontos em PontosExclusivos com o atributo Tarefa).
	Misturar = { Name = "TarefaMisturar", ActionText = "Misturar poção", ObjectText = "Bancada", Duration = 5, Points = 2, Minigame = { Kind = "Momento", Period = 1.6, Width = 0.16, MaxTime = 8 } },
	Microscopio = { Name = "TarefaMicroscopio", ActionText = "Mexer no microscópio", ObjectText = "Bancada", Duration = 4, Points = 2, Minigame = { Kind = "Sequencia", Length = 3, MaxTime = 8 } },
	RoubarMerenda = { Name = "TarefaMerenda", ActionText = "Roubar merenda", ObjectText = "Balcão", Duration = 4, Points = 2 },
	GuerraDeComida = { Name = "TarefaGuerraDeComida", ActionText = "Começar guerra de comida", ObjectText = "Mesa", Duration = 7, Points = 3 },
	DerrubarLivros = { Name = "TarefaLivros", ActionText = "Derrubar livros", ObjectText = "Carrinho", Duration = 5, Points = 2 },
	EntuparPia = { Name = "TarefaPia", ActionText = "Entupir a pia", ObjectText = "Pia", Duration = 5, Points = 3, Minigame = { Kind = "Sequencia", Length = 4, MaxTime = 9 } },
	ChutarBola = { Name = "TarefaBola", ActionText = "Chutar a bola", ObjectText = "Bola", Duration = 4, Points = 2, Minigame = { Kind = "Momento", Period = 1.3, Width = 0.14, MaxTime = 8 } },
	Cesta = { Name = "TarefaCesta", ActionText = "Arremessar bolas na cesta", ObjectText = "Cesto de bolas", Duration = 4, Points = 2, Minigame = { Kind = "Momento", Period = 1.2, Width = 0.15, MaxTime = 8 } },
	TrocarPlacar = { Name = "TarefaPlacar", ActionText = "Trocar o placar", ObjectText = "Placar", Duration = 5, Points = 3, Minigame = { Kind = "Sequencia", Length = 4, MaxTime = 9 } },
	Explodir = { Name = "TarefaExplodir", ActionText = "Misturar reagentes errados", ObjectText = "Bancada", Duration = 6, Points = 3, Minigame = { Kind = "Sequencia", Length = 5, MaxTime = 10 } },
	TrocarSuco = { Name = "TarefaSuco", ActionText = "Trocar o suco por vinagre", ObjectText = "Bebedouro", Duration = 5, Points = 2, Minigame = { Kind = "Momento", Period = 1.0, Width = 0.12, MaxTime = 8 } },
	Cadeira = {
		Name = "TarefaCadeira",
		ActionText = "Trocar cadeira do professor",
		ObjectText = "Mesa do professor",
		Duration = 5,
		Points = 3,
		Minigame = { Kind = "Momento", Period = 1.1, Width = 0.1, MaxTime = 8 },
	},
}
