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
		Inspecionar = {
			Name = "Inspecionar",
			Role = "Professor",
			Cooldown = 18,
			Range = 7, -- distância máxima, à frente do professor
			SuspectTime = 20, -- segundos em que quem terminou uma tarefa leva "provas" na mochila
			Embarrassed = 2.5, -- erro: o professor fica sem poder flagrar por esse tempo
		},
		CorridaGinasio = {
			Name = "Correr na quadra",
			Role = "Professor",
			Cooldown = 9,
			Duration = 3,
			Boost = 1.4,
		},
		Vigiar = {
			Name = "Vigiar",
			Role = "Aluno",
			Cooldown = 35,
			Duration = 10, -- fica parado; salva UM colega próximo de um flagrante e termina
			Radius = 18,
			MoveLimit = 3, -- se andar mais que isso, a vigia acaba
			NoteGrace = 3, -- segundos em que o colega salvo não é flagrado pelo bilhete que carrega
		},
		Corrida = {
			Name = "Correr",
			Role = "Aluno",
			Cooldown = 25,
			Duration = 4, -- segundos de velocidade extra; o professor ouve a correria
			Boost = 1.5,
		},
	},
	-- Ordem das habilidades por papel e aula: Q/X, R/Y e F/B.
	Order = {
		Professor = { "VirarRapido", "ChamarAtencao", "Inspecionar" },
		Aluno = { "Distracao", "Corrida", "Vigiar" },
	},
}

function AbilityDefinitions.forSlot(role: string?, slot: number, contactClass: boolean): string?
	if role == "Professor" and contactClass and slot == 3 then
		return "CorridaGinasio"
	end
	local list = if role == "Professor"
		then AbilityDefinitions.Order.Professor
		elseif role == "Aluno" then AbilityDefinitions.Order.Aluno
		else nil
	return list and list[slot]
end

return AbilityDefinitions
