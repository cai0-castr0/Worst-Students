--!strict
-- Habilidades por papel. O servidor valida papel, estado e recarga; o cliente só pede o uso.
local AbilityDefinitions = {
	Defs = {
		VirarRapido = {
			Name = "Virar rápido",
			Role = "Professor",
			Cooldown = 15,
		},
		ChamarAtencao = {
			Name = "Chamar atenção",
			Role = "Professor",
			Cooldown = 20,
			Duration = 3, -- segundos em que os alunos atingidos não podem começar tarefas
			Radius = 30,
		},
		Distracao = {
			Name = "Distração",
			Role = "Aluno",
			Cooldown = 30,
			Duration = 2.5, -- segundos em que o professor perto do barulho não consegue flagrar
			Radius = 25,
		},
	},
	-- Ordem das habilidades por papel: a posição é o botão/tecla (1 = Q ou X, 2 = R ou Y).
	Order = {
		Professor = { "VirarRapido", "ChamarAtencao" },
		Aluno = { "Distracao" },
	},
}

return AbilityDefinitions
