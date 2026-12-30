--!strict
-- Catálogo compartilhado; o servidor valida e contabiliza cada tarefa.
-- Minigame: tipo e dificuldade (regras em MinigameRules). Anim: gesto do aluno (ProceduralAnimator).
local Config = require(script.Parent.Config)

return {
	Bolinha = {
		Name = "TarefaBolinha",
		ActionText = "Jogar bolinha de papel",
		ObjectText = "Carteira",
		Duration = Config.TASK_DURATION,
		Points = 1,
		Anim = "Arremessar",
		Minigame = { Kind = "Mirar", Period = 1.6, Width = 0.16, MaxTime = 9 },
	},
	Cola = {
		Name = "TarefaCola",
		ActionText = "Colar na prova",
		ObjectText = "Carteira",
		Duration = 6,
		Points = 2,
		Anim = "Escrever",
		Minigame = { Kind = "Memoria", Length = 4, ShowTime = 1.8, MaxTime = 10 },
	},
	-- Tarefas exclusivas de mapas (pontos em PontosExclusivos com o atributo Tarefa).
	Misturar = { Name = "TarefaMisturar", ActionText = "Misturar poção", ObjectText = "Bancada", Duration = 5, Points = 2, Anim = "Misturar", Minigame = { Kind = "Equilibrio", Duration = 4, Half = 0.16, Need = 0.55, Frequency = 0.3, MaxTime = 8 } },
	Microscopio = { Name = "TarefaMicroscopio", ActionText = "Mexer no microscópio", ObjectText = "Bancada", Duration = 4, Points = 2, Anim = "Empurrar", Minigame = { Kind = "Sequencia", Length = 3, MaxTime = 8 } },
	RoubarMerenda = { Name = "TarefaMerenda", ActionText = "Roubar merenda", ObjectText = "Balcão", Duration = 4, Points = 2, Anim = "Pegar", Minigame = { Kind = "Equilibrio", Duration = 3.5, Half = 0.18, Need = 0.55, Frequency = 0.25, MaxTime = 7 } },
	GuerraDeComida = { Name = "TarefaGuerraDeComida", ActionText = "Começar guerra de comida", ObjectText = "Mesa", Duration = 7, Points = 3, Anim = "Arremessar", Minigame = { Kind = "Mirar", Period = 1.2, Width = 0.11, MaxTime = 9 } },
	DerrubarLivros = { Name = "TarefaLivros", ActionText = "Derrubar livros", ObjectText = "Carrinho", Duration = 5, Points = 2, Anim = "Empurrar", Minigame = { Kind = "Ritmo", Beats = 4, Gap = 0.6, Window = 0.2, MaxTime = 8 } },
	EntuparPia = { Name = "TarefaPia", ActionText = "Entupir a pia", ObjectText = "Pia", Duration = 5, Points = 3, Anim = "Empurrar", Minigame = { Kind = "Ritmo", Beats = 5, Gap = 0.55, Window = 0.18, MaxTime = 9 } },
	ChutarBola = { Name = "TarefaBola", ActionText = "Chutar a bola", ObjectText = "Bola", Duration = 4, Points = 2, Anim = "Chutar", Minigame = { Kind = "Momento", Period = 1.3, Width = 0.14, MaxTime = 8 } },
	Cesta = { Name = "TarefaCesta", ActionText = "Arremessar bolas na cesta", ObjectText = "Cesto de bolas", Duration = 4, Points = 2, Anim = "Arremessar", Minigame = { Kind = "Mirar", Period = 1.3, Width = 0.13, MaxTime = 8 } },
	TrocarPlacar = { Name = "TarefaPlacar", ActionText = "Trocar o placar", ObjectText = "Placar", Duration = 5, Points = 3, Anim = "Escrever", Minigame = { Kind = "Sequencia", Length = 4, MaxTime = 9 } },
	Explodir = { Name = "TarefaExplodir", ActionText = "Misturar reagentes errados", ObjectText = "Bancada", Duration = 6, Points = 3, Anim = "Misturar", Minigame = { Kind = "Sequencia", Length = 5, MaxTime = 10 } },
	TrocarSuco = { Name = "TarefaSuco", ActionText = "Trocar o suco por vinagre", ObjectText = "Bebedouro", Duration = 5, Points = 2, Anim = "Misturar", Minigame = { Kind = "Momento", Period = 1.0, Width = 0.12, MaxTime = 8 } },
	TrocarSal = { Name = "TarefaSal", ActionText = "Trocar o açúcar por sal", ObjectText = "Sacos", Duration = 4, Points = 2, Anim = "Pegar", Minigame = { Kind = "Memoria", Length = 3, ShowTime = 1.5, MaxTime = 9 } },
	DerrubarBandejas = { Name = "TarefaBandejas", ActionText = "Derrubar bandejas", ObjectText = "Pilha", Duration = 4, Points = 2, Anim = "Empurrar", Minigame = { Kind = "Ritmo", Beats = 3, Gap = 0.55, Window = 0.2, MaxTime = 7 } },
	Cadeira = {
		Name = "TarefaCadeira",
		ActionText = "Trocar cadeira do professor",
		ObjectText = "Mesa do professor",
		Duration = 5,
		Points = 3,
		Anim = "Empurrar",
		Minigame = { Kind = "Momento", Period = 1.1, Width = 0.1, MaxTime = 8 },
	},
}
