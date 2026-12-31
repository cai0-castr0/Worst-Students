--!strict
-- Configurações gerais da partida. Ajuste os valores aqui durante os testes.
local Config = {
	MIN_PLAYERS = 2, -- jogadores reais para iniciar enquanto não houver bots
	MAX_PLAYERS = 6,
	BOTS_ENABLED = true, -- quando ligado, bots completam as vagas e basta 1 jogador real
	ENTRANCE_DURATION = 5, -- cena de entrada do professor (0 desliga)
	TEACHER_CUE_DISTANCE = 24, -- alcance local dos passos e da sombra
	HIDE_MAX = 7, -- segundos escondido antes de ser puxado para fora
	HIDE_COOLDOWN = 8, -- espera depois de sair de um esconderijo
	HIDE_NOISE_RADIUS = 14, -- quem está perto ouve a entrada no esconderijo
	SCHOOL_NPCS_MAX = 12, -- teto de alunos do ambiente na partida (cada mapa define a sua quantidade)
	LOBBY_NPCS = 4, -- alunos do ambiente que passeiam pelo lobby
	STAGE_TRANSITION = 5, -- segundos de troca de aula (bolinha de sinal, ninguém age)
	ALLOWED_MAPS = { "Colegio", "Escola", "Refeitorio" }, -- mapas na votação (nil = todos); usada em testes
	-- Meta de pontos e duração dos mapas sem aulas (o Colégio tem meta por aula).
	MAP_RULES = {
		Escola = { Meta = 30, Duracao = 300 },
		Refeitorio = { Meta = 26, Duracao = 270 },
	},
	MAP_CARDS = {
		Colegio = { Text = "Quatro aulas em sequência: sala, ginásio, laboratório e refeitório.", Color = Color3.fromRGB(92, 153, 178), Rooms = { { 0, 0, 0.48, 0.42 }, { 0, 0.58, 0.48, 0.42 }, { 0.52, 0, 0.48, 0.42 }, { 0.52, 0.58, 0.48, 0.42 }, { 0, 0.44, 1, 0.12 } } },
		Escola = { Text = "Escola grande aberta: biblioteca, banheiro e pátio. Muito lugar para sumir.", Color = Color3.fromRGB(108, 164, 96), Rooms = { { 0, 0, 0.34, 0.42 }, { 0.36, 0, 0.34, 0.42 }, { 0.72, 0, 0.28, 0.42 }, { 0, 0.44, 1, 0.14 }, { 0, 0.6, 0.72, 0.4 }, { 0.74, 0.6, 0.26, 0.4 } } },
		Refeitorio = { Text = "Salão, cozinha e depósito. Guerra de comida e poças escorregadias.", Color = Color3.fromRGB(214, 130, 90), Rooms = { { 0, 0, 0.7, 1 }, { 0.73, 0, 0.27, 0.6 }, { 0.73, 0.63, 0.27, 0.37 } } },
	},
	MAP_NAMES = { Colegio = "Colégio", SalaDeAula = "Sala de aula", Laboratorio = "Laboratório", Refeitorio = "Refeitório", Escola = "Escola grande" },
	BOT_WALK_SPEED = 12,
	BOT_REACTION_MIN = 0.5, -- aluno-bot para a tarefa depois de ser visto por esse tempo (sorteado)
	BOT_REACTION_MAX = 1.6,
	BOT_CATCH_DELAY = 0.9, -- professor-bot espera esse tempo vendo a bagunça antes de flagrar
	BOT_PATIENCE = 8, -- segundos que o aluno-bot espera o professor parar de olhar
	-- Dificuldade dos bots. reaction e catchDelay multiplicam os tempos acima (maior = mais lento);
	-- memory = segundos que o professor lembra onde viu um aluno; mistake = chance de vacilar;
	-- hide = chance de o aluno-bot se esconder quando ameaçado. Ninguém ganha visão nem velocidade extra.
	BOT_DIFFICULTY = "Normal",
	BOT_EASY_GAMES = 3, -- nas primeiras partidas do Treino os bots jogam no Fácil
	BOT_LEVELS = {
		Facil = { reaction = 1.5, catchDelay = 1.8, memory = 3, mistake = 0.3, hide = 0.25 },
		Normal = { reaction = 1, catchDelay = 1, memory = 7, mistake = 0.12, hide = 0.6 },
		Dificil = { reaction = 0.7, catchDelay = 0.7, memory = 11, mistake = 0.04, hide = 0.85 },
	},
	TEACHER_PREFERENCE = nil, -- só para testes: "bot" ou "human" força o tipo do professor
	QUEUE_WAIT = 15, -- segundos até uma sala incompleta começar
	-- Quadrados do lobby. Solo começa logo após a contagem (com bots completando as vagas).
	ROOMS = {
		{ Name = "Treino", Size = 5, Solo = true, Color = Color3.fromRGB(255, 200, 60) },
		{ Name = "Sala de 3", Size = 3, Solo = false, Color = Color3.fromRGB(92, 153, 178) },
		{ Name = "Sala de 4", Size = 4, Solo = false, Color = Color3.fromRGB(120, 190, 110) },
		{ Name = "Sala de 5", Size = 5, Solo = false, Color = Color3.fromRGB(214, 130, 90) },
		{ Name = "Sala de 6", Size = 6, Solo = false, Color = Color3.fromRGB(180, 110, 200) },
	},
	ROUND_DURATION = 300, -- segundos
	LOBBY_DURATION = 10, -- segundos de contagem (e votação do mapa) depois que a sala fica pronta
	ENDING_DURATION = 8, -- segundos mostrando o resultado
	MAX_STRIKES = 3, -- vezes que um aluno pode ser pego antes de ir pra diretoria
	TASK_GOAL = 6, -- bolinhas de papel necessárias para os alunos vencerem
	TASK_DURATION = 3,
	-- Eventos aleatórios da partida (apagão e chamada surpresa)
	NOTE_ENABLED = true, -- bilhete passado de mão em mão (3.13)
	NOTE_PASSES = 3, -- passes para entregar o bilhete (menos se já passou por toda a turma)
	NOTE_POINTS = 1, -- pontos por passe
	NOTE_BONUS = 2, -- pontos extras na entrega, por passe feito (3 passes = 6)
	NOTE_PASS_DELAY = 4, -- segundos com o bilhete na mão antes de poder passá-lo
	NOTE_HOLD = 25, -- segundos até o bilhete se perder na mão de alguém
	NOTE_RESPAWN = 12, -- segundos até um novo bilhete aparecer
	EVENTS_ENABLED = true,
	EVENT_FIRST_MIN = 25, -- espera antes do primeiro evento
	EVENT_FIRST_MAX = 40,
	EVENT_GAP_MIN = 20, -- espera entre eventos
	EVENT_GAP_MAX = 35,
	EVENT_WARN = 2, -- aviso antes do efeito
	EVENT_DURATION = 8,
	BLACKOUT_VISION = 0.5, -- fração do alcance da visão do professor no apagão
	-- Fase 4: progresso salvo, moedas, placar e insígnias
	DATA_STORE_ENABLED = true, -- desligado: progresso só em memória (some ao sair)
	DATA_STORE_NAME = "Progresso_v1", -- no Studio ganha o sufixo _Studio para não mexer nos dados reais
	DATA_AUTOSAVE = 120, -- segundos entre salvamentos automáticos
	DATA_LOCK_TIMEOUT = 900, -- segundos até uma sessão travada de outro servidor ser considerada abandonada
	LEADERBOARD_NAME = "Vitorias_v1",
	LEADERBOARD_SIZE = 10,
	LEADERBOARD_REFRESH = 120, -- segundos entre leituras do placar global
	REWARDS = {
		TaskPoint = 2, -- moedas por ponto de tarefa concluída
		Catch = 5, -- moedas por flagra do professor
		Win = 20, -- moedas para quem está no lado vencedor
		Participation = 5, -- moedas por terminar a partida
		BotMultiplier = 0.5, -- partidas com bots rendem menos (evita farmar no Treino)
	},
	-- IDs das insígnias criadas no Creator Dashboard (0 = ainda não criada, não concede).
	BADGES = { PrimeiraVitoria = 0, PrimeiroFlagra = 0, CemTarefas = 0 },
	BADGE_TASKS = 100,
	CATCH_DISTANCE = 50,
	CATCH_VIEW_DOT = 0.5,
	GYM_TAG_DISTANCE = 3.5, -- distância entre os personagens para um flagra por contato
	GYM_TAG_GRACE = 2, -- tempo para o aluno se afastar após ser pego
	ANIMATIONS = {
		-- Geradas no Studio para avatares R15; podem precisar de permissão ao trocar o dono da experiência.
		Board = "rbxassetid://127847836598851",
		Task = "rbxassetid://129912530193505",
		Caught = "rbxassetid://102620463063613",
		Walk = "rbxassetid://507777826", -- animação padrão de caminhada R15 da Roblox
	},
	-- Música em loop por momento ("" = silêncio). Faixas da APM, do Creator Store.
	MUSIC = {
		Lobby = "rbxassetid://1839578771", -- Charming View Ukulele
		Partida = "rbxassetid://1839630999", -- Comic Situation
		Final = "rbxassetid://1848294293", -- Runaway Carousel (vai acelerando)
	},
	SOUNDS = {
		-- Creator Store: school bell (AleksiakPolice), paper (ProSoundEffects),
		-- success (0FFZ3TI) e alert (BunnyNabbit). Confira as permissões ao publicar.
		Bell = "rbxassetid://138704534210583",
		Paper = "rbxassetid://9125723704",
		Success = "rbxassetid://135165335432475",
		Caught = "rbxassetid://3165700530",
		DoorOpen = "rbxassetid://9120839174",
		TeacherStep = "rbxassetid://87061775498714",
		EventWarning = "rbxassetid://17208361335",
	},
}

return Config
