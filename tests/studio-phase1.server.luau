-- Executar apenas como Script temporário no StudioTestService; não incluído no jogo publicado.
local studio = game:GetService("StudioTestService")
local testName = studio:GetTestArgs()
if type(testName) ~= "string" or not string.match(testName, "^WorstStudents:") then
	return
end
local replicated = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local config = require(replicated:WaitForChild("Shared"):WaitForChild("Config"))
config.LOBBY_DURATION = if testName == "WorstStudents:vote" then 24 else 3
config.ROUND_DURATION = if testName == "WorstStudents:round"
		or testName == "WorstStudents:round3"
		or testName == "WorstStudents:hud"
		or testName == "WorstStudents:rooms"
	then 6
	else 25
if testName == "WorstStudents:join" then
	config.ROUND_DURATION = 15
end
config.ENDING_DURATION = 3
-- Os cenários antigos usam Bolinha segurando o botão e Cola com setas; os minigames novos têm cenários próprios.
local definitions = require(replicated.Shared:WaitForChild("TaskDefinitions"))
definitions.Bolinha.Minigame = nil
definitions.Cola.Minigame = ({
	minigamemirar = { Kind = "Mirar", Period = 1.6, Width = 0.16, MaxTime = 9 },
	minigamememoria = { Kind = "Memoria", Length = 4, ShowTime = 1.8, MaxTime = 10 },
	minigameritmo = { Kind = "Ritmo", Beats = 4, Gap = 0.6, Window = 0.2, MaxTime = 8 },
	minigameequilibrio = { Kind = "Equilibrio", Duration = 3.5, Half = 0.18, Need = 0.55, Frequency = 0.25, MaxTime = 7 },
})[string.match(testName, ":(.+)$")] or { Kind = "Sequencia", Length = 4, MaxTime = 9 }
config.QUEUE_WAIT = 1
config.MAP_RULES = {} -- metas e durações dos testes vêm de TASK_GOAL e ROUND_DURATION
config.ENTRANCE_DURATION = if testName == "WorstStudents:entrance" then 3 else 0
local botTest = testName == "WorstStudents:botstudents"
	or testName == "WorstStudents:botteacher"
	or testName == "WorstStudents:botlab"
	or testName == "WorstStudents:botcafe"
	or testName == "WorstStudents:botescola"
	or testName == "WorstStudents:fases"
local botTeacherTest = testName == "WorstStudents:botteacher"
config.BOT_EASY_GAMES = 0 -- jogador de teste é sempre novo: sem isso os bots do Treino jogam no Fácil
local gymTest = testName == "WorstStudents:gym"
config.ALLOWED_MAPS = if testName == "WorstStudents:vote" then nil
	elseif testName == "WorstStudents:botlab" then { "Laboratorio" }
	elseif testName == "WorstStudents:botcafe" then { "Refeitorio" }
	elseif testName == "WorstStudents:botescola" then { "Escola" }
	elseif gymTest or testName == "WorstStudents:fases" or testName == "WorstStudents:zones" then { "Colegio" }
	else { "SalaDeAula" }
config.BOTS_ENABLED = botTest
local roomQueueTest = testName == "WorstStudents:roomqueue"
if roomQueueTest then
	config.ROUND_DURATION = 10
end
if botTest then
	config.ROUND_DURATION = if botTeacherTest then 40 elseif testName == "WorstStudents:fases" then 200 elseif testName == "WorstStudents:botescola" then 120 else 60
	config.TASK_GOAL = if botTeacherTest then 99 elseif testName == "WorstStudents:botescola" then 8 else 2
	config.TEACHER_PREFERENCE = if botTeacherTest then "bot" else "human"
end

-- Leva jogadores simulados ao quadrado da sala de 3 sempre que estão livres no lobby.
task.spawn(function()
	local pads = workspace:WaitForChild("Lobby"):WaitForChild("Salas")
	local pad = pads:WaitForChild(if botTest then "Sala_1" else "Sala_2")
	while true do
		local state = replicated:GetAttribute("RoundState")
		if not roomQueueTest and testName ~= "WorstStudents:rooms" and (state == "Waiting" or state == "Intermission") then
			for index, player in players:GetPlayers() do
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root and not player:GetAttribute("FilaTexto") and player:GetAttribute("Role") == "Espectador" then
					root.CFrame = pad.CFrame + Vector3.new((index - 2) * 3, 4, 0)
				end
			end
		end
		task.wait(0.5)
	end
end)
if gymTest then
	config.ROUND_DURATION = 45
	config.STAGE_TRANSITION = 2
end
if gymTest or testName == "WorstStudents:fases" then
	task.spawn(function()
		local colegio = game:GetService("ServerStorage"):WaitForChild("Maps"):WaitForChild("Colegio")
		for _, entry in colegio:WaitForChild("Fases"):GetChildren() do
			entry:SetAttribute("Meta", if gymTest then 1 else 2)
		end
	end)
end
config.EVENTS_ENABLED = testName == "WorstStudents:events"
config.NOTE_ENABLED = testName == "WorstStudents:note"
if testName == "WorstStudents:note" then
	config.ROUND_DURATION = 90
	config.TASK_GOAL = 100
end
if testName == "WorstStudents:events" then
	config.EVENT_FIRST_MIN, config.EVENT_FIRST_MAX = 1, 1
	config.EVENT_GAP_MIN, config.EVENT_GAP_MAX = 1, 1
	config.EVENT_WARN = 1
	config.EVENT_DURATION = 3
	config.ROUND_DURATION = 60
end
if testName == "WorstStudents:hide" then
	config.HIDE_MAX = 3
	config.HIDE_COOLDOWN = 4
	config.ROUND_DURATION = 60
end
if testName == "WorstStudents:marathon" then
	config.LOBBY_DURATION = 1
	config.ENDING_DURATION = 1
end
if testName == "WorstStudents:task" or testName == "WorstStudents:marathon" then
	config.TASK_GOAL = 1
elseif testName == "WorstStudents:task2" or testName:match("^WorstStudents:minigame") then
	config.TASK_GOAL = 2
	-- Modo do cliente de teste: correct, wrong, fast, ui (setas pelo teclado virtual)
	replicated:SetAttribute("TestMinigameMode", testName:match("^WorstStudents:minigame(%a+)$") or "correct")
	local debugEvent = Instance.new("RemoteEvent")
	debugEvent.Name = "TestMinigameDbg"
	debugEvent.Parent = replicated
	debugEvent.OnServerEvent:Connect(function(_, message)
		replicated:SetAttribute("TestDbg", message)
	end)
elseif testName == "WorstStudents:chair" then
	config.TASK_GOAL = 3
end

local function waitUntil(condition, seconds, description)
	local deadline = os.clock() + seconds
	repeat
		if condition() then
			return
		end
		task.wait(0.1)
	until os.clock() > deadline
	local extra = replicated:GetAttribute("TestDbg")
	error("Tempo esgotado: " .. description .. (if extra then " | cliente: " .. tostring(extra) else ""))
end

local function findRoles()
	local teacher, students = nil, {}
	for _, player in players:GetPlayers() do
		if player:GetAttribute("Role") == "Professor" then
			assert(not teacher, "Mais de um professor")
			teacher = player
		elseif player:GetAttribute("Role") == "Aluno" then
			table.insert(students, player)
		end
	end
	assert(teacher and #students >= 1, "Papéis ausentes")
	return teacher, students
end

local ok, err = pcall(function()
	if testName == "WorstStudents:shopui" then
		local report = Instance.new("RemoteEvent")
		report.Name = "TestShopResponse"
		report.Parent = replicated
		local result
		report.OnServerEvent:Connect(function(_, message)
			result = message
		end)
		replicated:SetAttribute("TestShopUI", true)
		waitUntil(function()
			return result ~= nil
		end, 45, "interface de cosméticos")
		assert(result == "PASS", result)
		return
	end
	if testName == "WorstStudents:ambient" then
		local collection = game:GetService("CollectionService")
		waitUntil(function()
			return #collection:GetTagged("AlunoAmbiente") >= config.LOBBY_NPCS
		end, 30, "alunos do ambiente")
		local start = {}
		for _, model in collection:GetTagged("AlunoAmbiente") do
			assert(model:GetAttribute("Role") == nil, "NPC com papel")
			assert(not collection:HasTag(model, "BotParticipante"), "NPC marcado como bot de partida")
			start[model] = model:GetPivot().Position
		end
		task.wait(10)
		local moved = 0
		for model, position in start do
			if model.Parent and (model:GetPivot().Position - position).Magnitude > 3 then
				moved += 1
			end
		end
		assert(moved >= 1, "NPCs não andaram")
		return
	end
	if testName == "WorstStudents:entrance" then
		local response = Instance.new("RemoteEvent")
		response.Name = "TestPhase2Response"
		response.Parent = replicated
		local results = {}
		response.OnServerEvent:Connect(function(player, message)
			results[player] = message
		end)
		replicated:SetAttribute("TestEntrance", true)
		waitUntil(function()
			return replicated:GetAttribute("Cutscene") == "Entrada"
		end, 40, "cena de entrada")
		local teacher
		for _, player in players:GetPlayers() do
			if player:GetAttribute("Role") == "Professor" then
				teacher = player
			end
		end
		assert(teacher, "Professor sem papel na cena")
		local root = teacher.Character.HumanoidRootPart
		local before = root.Position
		assert(root.Anchored, "Professor deveria estar sob controle da cena")
		task.wait(1)
		assert((root.Position - before).Magnitude > 2, "Professor não andou na cena")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 15, "fim da cena")
		assert(replicated:GetAttribute("Cutscene") == nil, "Cena não terminou")
		assert(not root.Anchored, "Professor continuou preso")
		local spawnPoint = workspace.MapaAtivo.Spawns.Professor
		local flat = Vector3.new(root.Position.X - spawnPoint.Position.X, 0, root.Position.Z - spawnPoint.Position.Z)
		assert(flat.Magnitude < 4, "Professor não terminou no ponto inicial")
		waitUntil(function()
			local count = 0
			for _ in results do
				count += 1
			end
			return count >= 2
		end, 10, "respostas dos clientes")
		for player, message in results do
			assert(message == "PASS", player.Name .. ": " .. tostring(message))
		end
		return
	end
	if botTest then
		local collection = game:GetService("CollectionService")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 40, "início com bots")
		local human = players:GetPlayers()[1]
		local models = collection:GetTagged("BotParticipante")
		assert(#models == 4, "Quantidade de bots: " .. #models)
		local teachers, students = 0, 0
		for _, model in models do
			local name = model:FindFirstChildOfClass("Humanoid").DisplayName
			assert(string.find(name, "[BOT]", 1, true), "Bot sem identificação")
			if model:GetAttribute("Role") == "Professor" then
				teachers += 1
			elseif model:GetAttribute("Role") == "Aluno" then
				students += 1
			end
		end
		if not botTeacherTest then
			local expected = ({ ["WorstStudents:botlab"] = { "Laboratorio", "TarefaMisturar" }, ["WorstStudents:botcafe"] = { "Refeitorio", "TarefaMerenda" }, ["WorstStudents:botescola"] = { "Escola", "TarefaPia" }, ["WorstStudents:fases"] = { "Colegio", "TarefaPlacar" } })[testName]
			if expected then
				assert(workspace.MapaAtivo:GetAttribute("Mapa") == expected[1], "Mapa errado")
				assert(workspace.MapaAtivo:FindFirstChild(expected[2], true), "Tarefa exclusiva ausente")
			end
				if testName == "WorstStudents:botescola" then
				-- A escola precisa ser percorrível: do spawn de aluno e do professor até cada tarefa, patrulha e diretoria.
				local map = workspace.MapaAtivo
				local pathfinding = game:GetService("PathfindingService")
				local function reachable(from, to, label)
					local path = pathfinding:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
					path:ComputeAsync(from, to)
					assert(path.Status == Enum.PathStatus.Success, "Sem caminho: " .. label .. " " .. tostring(to))
				end
				local student = map.Spawns.Aluno1.Position
				local teacherSpawn = map.Spawns.Professor.Position
				local count = 0
				for _, descendant in map:GetDescendants() do
					local target = descendant:IsA("BasePart") and descendant:GetAttribute("Tarefa")
					if target then
						count += 1
						local goal = descendant.Position + Vector3.new(0, -descendant.Position.Y + 3, 0) + Vector3.new(0, 0, 4)
						reachable(student, goal, "aluno até " .. descendant.Name)
					end
				end
				assert(count >= 3, "Tarefas exclusivas da escola: " .. count)
				for _, point in map.Patrulha:GetChildren() do
					reachable(teacherSpawn, point.Position, "professor até " .. point.Name)
				end
				reachable(student, map.Diretoria.Position, "aluno até a diretoria")
				-- Alunos do ambiente na escola: circulam, sem papel e fora da contagem de bots da partida.
				local function inSchool()
					local list = {}
					for _, model in collection:GetTagged("AlunoAmbiente") do
						local position = model:GetPivot().Position
						if math.abs(position.X) < 85 and math.abs(position.Z) < 52 then
							table.insert(list, model)
						end
					end
					return list
				end
				waitUntil(function()
					return #inSchool() >= 8
				end, 20, "alunos do ambiente na escola")
				local before = {}
				for _, model in inSchool() do
					assert(model:GetAttribute("Role") == nil, "NPC da escola com papel")
					assert(not collection:HasTag(model, "BotParticipante"), "NPC da escola marcado como bot")
					before[model] = model:GetPivot().Position
				end
				local moved = {}
				for _ = 1, 16 do
					task.wait(0.5)
					for model, position in before do
						if model.Parent and (model:GetPivot().Position - position).Magnitude > 3 then
							moved[model] = true
						end
					end
				end
				local count = 0
				for _ in moved do
					count += 1
				end
				assert(count >= 3, "NPCs da escola quase não andaram: " .. count)
			end
			assert(human:GetAttribute("Role") == "Professor" and students == 4, "Papéis: professor humano e 4 bots alunos | humano=" .. tostring(human:GetAttribute("Role")) .. " alunos=" .. students .. " professores=" .. teachers)
			local seenStages = {}
			if testName == "WorstStudents:fases" then
				task.spawn(function()
					while replicated:GetAttribute("RoundState") ~= "Ending" do
						local current = replicated:GetAttribute("Stage")
						if current and not seenStages[current] then
							seenStages[current] = true
							local map = workspace:FindFirstChild("MapaAtivo")
							local spawnFolder = map and (map:FindFirstChild("Spawns" .. (if current > 1 then current else "")))
							local anchor = spawnFolder and spawnFolder:FindFirstChild("Professor")
							task.wait(1)
							local root = human.Character and human.Character:FindFirstChild("HumanoidRootPart")
							assert(not anchor or not root or (root.Position - anchor.Position).Magnitude < 40, "Professor não foi para a sala da fase " .. current)
						end
						task.wait(0.2)
					end
				end)
			end
			waitUntil(function()
				return replicated:GetAttribute("RoundState") == "Ending"
			end, if testName == "WorstStudents:fases" then 190 elseif testName == "WorstStudents:botescola" then 115 else 55, "fim da partida com alunos-bot")
			if testName == "WorstStudents:fases" then
				for number = 1, 4 do
					assert(seenStages[number], "Fase não alcançada: " .. number)
				end
			end
			assert(replicated:GetAttribute("RoundWinner") == "Students", "Alunos-bot não venceram")
			assert(replicated:GetAttribute("TasksDone") >= config.TASK_GOAL, "Tarefas dos bots não contaram")
		else
			assert(human:GetAttribute("Role") == "Aluno" and teachers == 1 and students == 3, "Papéis: professor-bot e aluno humano")
			human:SetAttribute("FazendoTarefa", true)
			waitUntil(function()
				return (replicated:GetAttribute("Catches") or 0) >= 1
			end, 35, "flagra do professor-bot")
		end
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Waiting"
		end, 60, "volta à espera")
		assert(#collection:GetTagged("BotParticipante") == 0, "Bots não foram removidos")
		if testName == "WorstStudents:botescola" then
			for _, model in collection:GetTagged("AlunoAmbiente") do
				local position = model:GetPivot().Position
				assert(not (math.abs(position.X) < 85 and math.abs(position.Z) < 52), "NPC da escola não foi removido")
			end
		end
		return
	end
	if testName == "WorstStudents:vote" then
		local manager = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("RoundManager"))
		local response = Instance.new("RemoteEvent")
		response.Name = "TestPhase2Response"
		response.Parent = replicated
		local results = {}
		response.OnServerEvent:Connect(function(player, message)
			results[player] = message
			if message ~= "PASS" then
				replicated:SetAttribute("TestDbg", tostring(message))
			end
		end)
		replicated:SetAttribute("TestVoteUI", true)
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Intermission"
		end, 40, "contagem com votação")
		local options = replicated:GetAttribute("MapOptions")
		for _, name in { "SalaDeAula", "Laboratorio", "Refeitorio" } do
			assert(string.find(options, name, 1, true), "Opção ausente: " .. name)
		end
		assert(not manager.vote(players:GetPlayers()[1], "Inexistente"), "Voto inválido aceito")
		waitUntil(function()
			return replicated:GetAttribute("Votos_Refeitorio") == 2
		end, 18, "dois votos no refeitório")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 40, "início da partida")
		assert(workspace.MapaAtivo:GetAttribute("Mapa") == "Refeitorio", "Mapa vencedor não carregou")
		assert(replicated:GetAttribute("MapOptions") == nil, "Votação não foi encerrada")
		waitUntil(function()
			local count = 0
			for _ in results do
				count += 1
			end
			return count >= 2
		end, 5, "respostas dos clientes")
		for player, message in results do
			assert(message == "PASS", player.Name .. ": " .. tostring(message))
		end
		return
	end
	if roomQueueTest then
		local pads = workspace:WaitForChild("Lobby"):WaitForChild("Salas")
		waitUntil(function()
			local connected = players:GetPlayers()
			if #connected ~= 4 then
				return false
			end
			for _, player in connected do
				if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
					return false
				end
			end
			return true
		end, 40, "quatro jogadores no lobby")
		local list = players:GetPlayers()
		local function move(index, pad, offset)
			list[index].Character:PivotTo(pad.CFrame * CFrame.new(offset, 4, 0))
		end
		move(1, pads.Sala_2, -2)
		move(2, pads.Sala_2, 2)
		move(3, pads.Sala_3, -2)
		move(4, pads.Sala_3, 2)
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 20, "primeira sala jogando")
		local firstMap = workspace.MapaAtivo
		for index, player in list do
			assert((player:GetAttribute("Role") ~= "Espectador") == (index <= 2), "Participante de outra fila na primeira partida")
		end
		list[4].Character:PivotTo(pads.Sala_3.CFrame * CFrame.new(0, 4, 12))
		waitUntil(function()
			local text = list[3]:GetAttribute("FilaTexto")
			return text and text:find("1/4", 1, true) and text:find("Fila aberta", 1, true)
		end, 3, "fila aberta durante a partida")
		assert(not list[4]:GetAttribute("FilaTexto"), "Jogador que saiu continua na fila")
		move(4, pads.Sala_3, 2)
		waitUntil(function()
			local text = list[4]:GetAttribute("FilaTexto")
			return text and text:find("2/4", 1, true)
		end, 3, "entrada na fila durante a partida")
		assert(workspace.MapaAtivo == firstMap and replicated:GetAttribute("RoundState") == "Playing", "A fila interferiu na primeira partida")
		waitUntil(function()
			local activeMap = workspace:FindFirstChild("MapaAtivo")
			return activeMap and activeMap ~= firstMap and replicated:GetAttribute("RoundState") == "Playing"
		end, 20, "segunda sala jogando")
		assert(not firstMap.Parent, "Mapa anterior não foi removido")
		for index, player in list do
			assert((player:GetAttribute("Role") ~= "Espectador") == (index >= 3), "Participante de outra fila na segunda partida")
		end
		return
	end
	if testName == "WorstStudents:rooms" then
		local pads = workspace:WaitForChild("Lobby"):WaitForChild("Salas")
		for index in config.ROOMS do
			assert(pads:FindFirstChild("Sala_" .. index), "Quadrado ausente: " .. index)
		end
		waitUntil(function()
			return #players:GetPlayers() >= 3
		end, 30, "três jogadores")
		local list = players:GetPlayers()
		local pad = pads.Sala_3
		for index = 1, 2 do
			list[index].Character:WaitForChild("HumanoidRootPart").CFrame = pad.CFrame + Vector3.new((index - 1.5) * 3, 4, 0)
		end
		waitUntil(function()
			local text = list[1]:GetAttribute("FilaTexto")
			return text and string.find(text, "2/4", 1, true) ~= nil
		end, 5, "fila com 2/4")
		assert(list[3]:GetAttribute("FilaTexto") == nil, "Jogador fora do quadrado entrou na fila")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 20, "início da sala")
		assert(list[3]:GetAttribute("Role") == "Espectador", "Jogador fora da sala recebeu papel")
		local roles = { list[1]:GetAttribute("Role"), list[2]:GetAttribute("Role") }
		table.sort(roles)
		assert(roles[1] == "Aluno" and roles[2] == "Professor", "Sorteio de papéis na sala")
		assert(list[3].Character.HumanoidRootPart.Position.Z > 50, "Jogador fora da sala saiu do lobby")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Waiting" and list[1]:GetAttribute("Role") == "Espectador"
		end, 30, "volta ao lobby")
		assert(list[1].Character.HumanoidRootPart.Position.Z > 50, "Jogador não voltou ao lobby")
		return
	end
	if testName == "WorstStudents:leave" then
		waitUntil(function()
			return #players:GetPlayers() >= 2 and replicated:GetAttribute("RoundState") == "Intermission"
		end, 40, "intervalo com dois jogadores")
		replicated:SetAttribute("TestLeaveUserId", players:GetPlayers()[2].UserId)
		waitUntil(function()
			return #players:GetPlayers() == 1 and replicated:GetAttribute("RoundState") == "Waiting"
		end, 15, "volta à espera após saída")
		return
	end
	if testName == "WorstStudents:marathon" then
		for round = 1, 5 do
			waitUntil(function()
				return replicated:GetAttribute("RoundState") == "Playing"
			end, 40, "início da rodada " .. round)
			local _, students = findRoles()
			local map = workspace:WaitForChild("MapaAtivo")
			local prompt = map:FindFirstChild("TarefaBolinha", true)
			students[1].Character:PivotTo(CFrame.new(prompt.Parent.Position + Vector3.new(0, 3, 0)))
			replicated:SetAttribute("TestMarathonRound", round)
			waitUntil(function()
				return replicated:GetAttribute("RoundState") == "Ending"
			end, 20, "resultado da rodada " .. round)
			assert(replicated:GetAttribute("RoundWinner") == "Students", "Vencedor da rodada " .. round)
		end
		return
	end
	waitUntil(function()
		return replicated:GetAttribute("RoundState") == "Playing"
	end, 40, "início da partida")
	local teacher, students = findRoles()
	local map = workspace:FindFirstChild("MapaAtivo")
	assert(map and map:FindFirstChild("Spawns") and map:FindFirstChild("Diretoria"), "Mapa incompleto")
	local prompt = map:FindFirstChild("TarefaBolinha", true)
	assert(prompt and map:FindFirstChild("EscreverNoQuadro", true), "Interações ausentes")
	assert(students[1].Character:FindFirstChild("FlagrarAluno"), "Detector de flagrante ausente")

	if testName == "WorstStudents:round" or testName == "WorstStudents:round3" then
		if testName == "WorstStudents:round3" then
			assert(#students == 2, "Esperados dois alunos com três jogadores")
		end
		assert(
			(teacher.Character:GetPivot().Position - map.Spawns.Professor.Position).Magnitude < 8,
			"Spawn professor"
		)
		assert(
			(students[1].Character:GetPivot().Position - map.Spawns.Aluno1.Position).Magnitude < 8,
			"Spawn aluno"
		)
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 20, "fim por tempo")
		assert(replicated:GetAttribute("RoundWinner") == "Teacher", "Vencedor ao acabar o tempo")
		assert(not workspace:FindFirstChild("MapaAtivo"), "Mapa não removido")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Intermission"
		end, 15, "próxima rodada")
	elseif
		testName == "WorstStudents:task"
		or testName == "WorstStudents:task2"
		or testName == "WorstStudents:chair"
		or testName:match("^WorstStudents:minigame")
	then
		local taskName = if testName == "WorstStudents:task2" or testName:match("^WorstStudents:minigame")
			then "TarefaCola"
			elseif testName == "WorstStudents:chair" then "TarefaCadeira"
			else "TarefaBolinha"
		prompt = map:FindFirstChild(taskName, true)
		assert(prompt, "Tarefa ausente: " .. taskName)
		students[1].Character:PivotTo(CFrame.new(prompt.Parent.Position + Vector3.new(0, 3, 0)))
		replicated:SetAttribute("TestTaskName", taskName)
		replicated:SetAttribute("TestTaskReady", true)
		waitUntil(function()
			return students[1]:GetAttribute("FazendoTarefa") == true
		end, 8, "tarefa iniciada")
		local mode = replicated:GetAttribute("TestMinigameMode")
		if mode == "wrong" or mode == "fast" then
			waitUntil(function()
				return students[1]:GetAttribute("FazendoTarefa") == false
			end, 8, "falha do minigame")
			assert((replicated:GetAttribute("TasksDone") or 0) == 0, "Falha do minigame concedeu pontos: " .. tostring(replicated:GetAttribute("TasksDone")))
			waitUntil(function()
				return students[1]:GetAttribute("FazendoTarefa") == true
			end, 10, "nova tentativa")
		end
		local humanoid = students[1].Character:FindFirstChildOfClass("Humanoid")
		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			waitUntil(function()
				for _, track in animator:GetPlayingAnimationTracks() do
					if
						track.Animation
						and track.Animation.AnimationId == config.ANIMATIONS.Task
						and track.IsPlaying
						and track.Length > 0
					then
						return true
					end
				end
				return false
			end, 2, "animação da tarefa")
		end
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 20, "vitória por tarefa")
		assert(replicated:GetAttribute("TasksDone") == config.TASK_GOAL, "Tarefa não contabilizada")
		assert(replicated:GetAttribute("RoundWinner") == "Students", "Vitória dos alunos")
	elseif testName == "WorstStudents:hide" then
		local seat = map.Carteiras:GetChildren()[1]:FindFirstChild("Assento", true)
		students[1].Character:PivotTo(CFrame.new(seat.Position + Vector3.new(0, 3, 2)))
		local humanoid = students[1].Character:FindFirstChildOfClass("Humanoid")
		local head = students[1].Character.Head
		local gameService = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("GameService"))
		local counter = 0
		local function press(attribute)
			counter += 1
			replicated:SetAttribute(attribute, counter)
		end
		replicated:SetAttribute("TestHideReady", true)
		task.wait(1)
		-- 1. Entra no esconderijo: some da vista, fica parado e não pode ser flagrado.
		press("TestHideTrigger")
		waitUntil(function()
			return students[1]:GetAttribute("Escondido") == true
		end, 8, "esconder-se")
		assert(humanoid.WalkSpeed == 0, "Escondido deve ficar parado")
		assert(head.Transparency > 0.5, "Escondido deve ficar quase invisível")
		students[1]:SetAttribute("FazendoTarefa", true)
		gameService.tryCatch(teacher, students[1])
		assert((replicated:GetAttribute("Catches") or 0) == 0, "Flagrou aluno escondido")
		students[1]:SetAttribute("FazendoTarefa", false)
		-- 2. Estoura o limite de tempo e volta ao normal.
		waitUntil(function()
			return students[1]:GetAttribute("Escondido") == false
		end, config.HIDE_MAX + 4, "limite do esconderijo")
		assert(humanoid.WalkSpeed > 0 and head.Transparency < 0.1, "Não restaurou o personagem")
		-- 3. Não abusa: durante a recarga o pedido é recusado.
		press("TestHideTrigger")
		task.wait(1.2)
		assert(students[1]:GetAttribute("Escondido") ~= true, "Esconderijo repetido durante a recarga")
		task.wait(config.HIDE_COOLDOWN)
		-- 4. Depois da recarga volta a funcionar e o jogador pode sair antes do limite.
		press("TestHideTrigger")
		waitUntil(function()
			return students[1]:GetAttribute("Escondido") == true
		end, 8, "esconder-se de novo")
		press("TestHideExit")
		waitUntil(function()
			return students[1]:GetAttribute("Escondido") == false
		end, 3, "sair do esconderijo")
	elseif testName == "WorstStudents:events" then
		local gameService = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("GameService"))
		-- Em pleno ar, sem paredes: só a regra de visão decide.
		local function place(position, root, facing)
			root.Anchored = true
			root.CFrame = CFrame.lookAt(position, position + facing)
		end
		local origin = Vector3.new(0, 400, 0)
		local teacherRoot = teacher.Character.HumanoidRootPart
		local studentRoot = students[1].Character.HumanoidRootPart
		local seen = {}
		local deadline = os.clock() + 40
		while os.clock() < deadline and not (seen.Apagao and seen.Chamada) do
			local kind = replicated:GetAttribute("EventoAtual")
			if kind and not seen[kind] then
				seen[kind] = true
				assert(replicated:GetAttribute("EventoAte"), "Evento sem prazo")
				if kind == "Apagao" then
					-- 35 studs à frente: visível normalmente, invisível no apagão (alcance 25).
					place(origin, teacherRoot, Vector3.new(0, 0, -1))
					place(origin + Vector3.new(0, 0, -35), studentRoot, Vector3.new(0, 0, 1))
					assert(not gameService.canSee(teacher, students[1]), "Apagão não reduziu a visão")
				else
					-- 10 studs atrás do professor: só enxerga na chamada surpresa.
					place(origin, teacherRoot, Vector3.new(0, 0, -1))
					place(origin + Vector3.new(0, 0, 10), studentRoot, Vector3.new(0, 0, 1))
					assert(gameService.canSee(teacher, students[1]), "Chamada não deu visão total")
				end
			end
			task.wait(0.05)
		end
		assert(seen.Apagao and seen.Chamada, "Nem todos os eventos ocorreram")
		-- Fora de evento a visão volta ao normal.
		waitUntil(function()
			return replicated:GetAttribute("EventoAtual") == nil and replicated:GetAttribute("EventoAviso") == nil
		end, 10, "fim do evento")
		place(origin, teacherRoot, Vector3.new(0, 0, -1))
		place(origin + Vector3.new(0, 0, 10), studentRoot, Vector3.new(0, 0, 1))
		assert(not gameService.canSee(teacher, students[1]), "Visão não voltou ao normal")
	elseif testName == "WorstStudents:note" then
		local service = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("GameService"))
		local state = service.noteState
		waitUntil(function()
			return state.part ~= nil
		end, 15, "bilhete aparecer")
		assert(state.part:FindFirstChild("PegarBilhete"), "Botão de pegar ausente")
		waitUntil(function()
			local _, list = findRoles()
			students = list
			return #list >= 2
		end, 10, "dois alunos")
		local a, b = students[1], students[2]
		task.wait(5) -- entrada da turma
		-- O servidor confere a distância: os dois alunos ficam ao lado do bilhete.
		local function gather()
			for index, student in { a, b } do
				student.Character.HumanoidRootPart.Anchored = true
				student.Character:PivotTo(CFrame.new(state.part.Position + Vector3.new(index * 4 - 6, 0, 3)))
			end
			task.wait(0.2)
		end
		local passDelay = config.NOTE_PASS_DELAY + 0.3
		gather()
		state.takeHandler(teacher)
		assert(state.holder == nil, "Professor pegou o bilhete")
		state.takeHandler(a)
		assert(state.holder == a and a:GetAttribute("Bilhete") == true, "Aluno não pegou o bilhete")
		state.passHandler(b)
		assert(state.holder == a, "Passou o bilhete antes da espera")
		task.wait(passDelay)
		assert(a.Character.HumanoidRootPart:FindFirstChild("PassarBilhete"), "Botão de passar ausente")
		state.passHandler(a)
		assert(state.holder == a, "Passou o bilhete para si mesmo")
		-- Com dois alunos, um passe já percorre a turma inteira: entrega com 1 ponto + bônus de um passe.
		local before = replicated:GetAttribute("TasksDone") or 0
		local handler = state.passHandler
		handler(b)
		assert(state.holder == nil and a:GetAttribute("Bilhete") == nil and b:GetAttribute("Bilhete") == nil, "Entrega")
		handler(a)
		local gained = (replicated:GetAttribute("TasksDone") or 0) - before
		assert(gained == config.NOTE_POINTS + config.NOTE_BONUS, "Pontos da entrega: " .. tostring(gained))
		-- O professor flagra quem carrega o bilhete: advertência e bilhete confiscado.
		waitUntil(function()
			return state.part ~= nil
		end, 25, "novo bilhete")
		gather()
		state.takeHandler(b)
		assert(state.holder == b, "Segundo bilhete não foi pego")
		local teacherRoot, bRoot = teacher.Character.HumanoidRootPart, b.Character.HumanoidRootPart
		teacherRoot.Anchored, bRoot.Anchored = true, true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		b.Character:PivotTo(CFrame.new(0, 6, -55))
		task.wait(0.4)
		service.tryCatch(teacher, b)
		assert(b:GetAttribute("Advertencias") == 1, "Flagrante do portador do bilhete")
		assert(state.holder == nil and b:GetAttribute("Bilhete") == nil, "Bilhete não foi confiscado")
	elseif gymTest then
		local service = require(game:GetService("ServerScriptService").Server.GameService)
		local abilities = require(replicated.Shared.AbilityDefinitions)
		local student = students[1]
		local teacherRoot, studentRoot = teacher.Character.HumanoidRootPart, student.Character.HumanoidRootPart
		local humanoid = teacher.Character:FindFirstChildOfClass("Humanoid")
		local normalSpeed = humanoid.WalkSpeed
		local response = Instance.new("RemoteEvent")
		response.Name = "TestPhase2Response"
		response.Parent = replicated
		local hudPassed = nil
		response.OnServerEvent:Connect(function(player, passed)
			if player == teacher then
				hudPassed = passed
			end
		end)
		assert(not service.useAbility(teacher, "CorridaGinasio"), "Corrida liberada na sala de aula")
		studentRoot.Anchored = true
		studentRoot.CFrame = CFrame.new(prompt.Parent.Position + Vector3.new(0, 3, 0))
		game:GetService("CollectionService"):AddTag(prompt, "WorstStudentsGymTestTask")
		replicated:SetAttribute("TestGymUI", true)
		replicated:SetAttribute("TestTaskReady", true)
		waitUntil(function()
			return replicated:GetAttribute("Stage") == 2
		end, 12, "entrada no ginásio")
		assert(replicated:GetAttribute("FlagraPorContato"), "Regra da quadra não foi publicada")
		assert(not prompt.Enabled and map:FindFirstChild("TarefaCesta", true).Enabled, "Tarefas incorretas no ginásio")
		assert(student.Character.FlagrarAluno.MaxActivationDistance == 0, "Detector de clique ativo no ginásio")

		local court = map.LimiteQuadra
		local center = court.Position - Vector3.new(0, 3, 0)
		local inside = center + Vector3.new(0, 0, -6)
		local outside = center - Vector3.new(0, 0, court.Size.Z / 2 + 2)
		local function place(root, position)
			root.Anchored = true
			root.CFrame = CFrame.new(position)
		end
		place(teacherRoot, inside)
		place(studentRoot, inside + Vector3.new(0, 0, 3))
		task.wait(0.3)
		assert(student:GetAttribute("Advertencias") == 0, "Contato durante a transição")
		place(teacherRoot, outside)
		place(studentRoot, outside + Vector3.new(2, 0, 0))
		task.wait(config.STAGE_TRANSITION)
		assert(student:GetAttribute("Advertencias") == 0, "Contato fora da quadra")
		assert(not service.useAbility(teacher, "CorridaGinasio"), "Corrida fora da quadra")
		place(teacherRoot, inside)
		place(studentRoot, inside - Vector3.new(0, 0, 10))
		student:SetAttribute("FazendoTarefa", true)
		assert(service.canSee(teacher, student), "Aluno deveria estar visível para o teste de clique")
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagra por clique no ginásio")
		place(studentRoot, inside - Vector3.new(0, 0, 4))
		student:SetAttribute("Suspeito", true)
		assert(not service.useAbility(teacher, "Inspecionar"), "Inspeção liberada no ginásio")
		student:SetAttribute("FazendoTarefa", false)
		place(studentRoot, inside + Vector3.new(0, 0, 3))
		local wall = Instance.new("Part")
		wall.Anchored = true
		wall.Size = Vector3.new(4, 5, 1)
		wall.Position = inside + Vector3.new(0, 0, 1.5)
		wall.Parent = map
		task.wait(0.3)
		assert(student:GetAttribute("Advertencias") == 0, "Flagra atravessou um obstáculo")
		wall:Destroy()
		waitUntil(function()
			return student:GetAttribute("Advertencias") == 1
		end, 2, "flagra por contato sem tarefa e fora do campo de visão")
		task.wait(config.GYM_TAG_GRACE + 0.2)
		assert(student:GetAttribute("Advertencias") == 1, "O mesmo contato deu várias advertências")
		place(studentRoot, inside + Vector3.new(7, 0, 0))
		task.wait(0.2)

		local sprint = abilities.Defs.CorridaGinasio
		local sprintSpeed = normalSpeed * sprint.Boost
		assert(service.useAbility(teacher, "CorridaGinasio"), "Corrida não iniciou")
		waitUntil(function()
			return math.abs(humanoid.WalkSpeed - sprintSpeed) < 0.05
		end, 2, "velocidade da corrida")
		waitUntil(function()
			return humanoid.WalkSpeed == normalSpeed
		end, sprint.Duration + 1, "fim do fôlego")
		assert(not service.useAbility(teacher, "CorridaGinasio"), "Recarga ignorada")
		waitUntil(function()
			return service.useAbility(teacher, "CorridaGinasio")
		end, sprint.Cooldown, "corrida após recuperar o fôlego")
		waitUntil(function()
			return math.abs(humanoid.WalkSpeed - sprintSpeed) < 0.05
		end, 2, "velocidade após recarga")
		place(teacherRoot, outside)
		waitUntil(function()
			return humanoid.WalkSpeed == normalSpeed
		end, 2, "velocidade ao sair da quadra")
		place(teacherRoot, inside)
		task.wait(0.2)
		assert(humanoid.WalkSpeed == normalSpeed, "Entrar na quadra reativou a corrida cancelada")

		place(studentRoot, inside + Vector3.new(0, 0, 3))
		waitUntil(function()
			return student:GetAttribute("Advertencias") == 2
		end, 2, "nova advertência após se afastar")
		assert(hudPassed, "HUD do professor não trocou Flagrar pela corrida na quadra")
	elseif testName == "WorstStudents:zones" then
		local gameService = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("GameService"))
		local origin = Vector3.new(0, 400, 0)
		local teacherRoot = teacher.Character.HumanoidRootPart
		local studentRoot = students[1].Character.HumanoidRootPart
		local function place(root, position, facing)
			root.Anchored = true
			root.CFrame = CFrame.lookAt(position, position + facing)
		end
		place(teacherRoot, origin, Vector3.new(0, 0, -1))
		place(studentRoot, origin + Vector3.new(0, 0, -20), Vector3.new(0, 0, 1))
		assert(gameService.canSee(teacher, students[1]), "Sem fumaça o professor deve ver")
		gameService.addZone("Fumaca", origin + Vector3.new(0, 0, -20), 12, 6)
		assert(not gameService.canSee(teacher, students[1]), "Fumaça não escondeu o aluno")
		-- Poça: o professor fica lento dentro dela e volta ao normal fora.
		teacherRoot.Anchored = false
		local humanoid = teacher.Character:FindFirstChildOfClass("Humanoid")
		task.wait(1)
		local normal = humanoid.WalkSpeed
		teacherRoot.Anchored = true
		gameService.addZone("Poca", origin, 8, 6)
		teacherRoot.Anchored = false
		teacherRoot.CFrame = CFrame.new(origin)
		teacherRoot.Anchored = true
		waitUntil(function()
			return humanoid.WalkSpeed < normal * 0.6
		end, 5, "professor lento na poça")
		teacherRoot.CFrame = CFrame.new(origin + Vector3.new(60, 0, 0))
		waitUntil(function()
			return humanoid.WalkSpeed >= normal * 0.95
		end, 5, "velocidade normal fora da poça")
	elseif testName == "WorstStudents:board" then
		local board = map:FindFirstChild("Lousa", true)
		teacher.Character:PivotTo(CFrame.new(board.Position + Vector3.new(0, -3, 3)))
		replicated:SetAttribute("TestBoardReady", true)
		waitUntil(function()
			return teacher:GetAttribute("DeCostas") == true
		end, 10, "professor escrevendo")
		local humanoid = teacher.Character:FindFirstChildOfClass("Humanoid")
		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			waitUntil(function()
				for _, track in animator:GetPlayingAnimationTracks() do
					if
						track.Animation
						and track.Animation.AnimationId == config.ANIMATIONS.Board
						and track.IsPlaying
						and track.Length > 0
					then
						return true
					end
				end
				return false
			end, 2, "animação do quadro")
		end
		waitUntil(function()
			return teacher:GetAttribute("DeCostas") == false
		end, 10, "professor parou de escrever")
	elseif testName == "WorstStudents:join" then
		local initial = {}
		for _, player in players:GetPlayers() do
			initial[player] = true
		end
		studio:AddPlayers(1)
		local newcomer
		waitUntil(function()
			for _, player in players:GetPlayers() do
				if not initial[player] then
					newcomer = player
				end
			end
			return newcomer and newcomer.Character and newcomer.Character:FindFirstChild("HumanoidRootPart")
		end, 20, "entrada de novo jogador")
		task.wait(0.5)
		assert(newcomer:GetAttribute("Role") == "Espectador", "Entrada no meio da partida")
		assert(
			(newcomer.Character:GetPivot().Position - Vector3.new(0, 4, 75)).Magnitude < 15,
			"Entrada no lobby"
		)
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 15, "fim da primeira partida")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Playing"
		end, 15, "rodada com novo jogador")
		assert(newcomer:GetAttribute("Role") ~= "Espectador", "Novo jogador não entrou na rodada seguinte")
	elseif testName == "WorstStudents:abilities" then
		local service = require(game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("GameService"))
		local student = students[1]
		assert(not service.useAbility(student, "VirarRapido"), "Aluno usou habilidade do professor")
		assert(not service.useAbility(teacher, "Distracao"), "Professor usou habilidade do aluno")
		assert(not service.useAbility(teacher, "Inexistente"), "Habilidade inexistente")
		teacher:SetAttribute("DeCostas", true)
		assert(service.useAbility(teacher, "VirarRapido"), "Virar rápido falhou")
		assert(teacher:GetAttribute("DeCostas") == false, "Professor continuou de costas")
		assert(not service.useAbility(teacher, "VirarRapido"), "Ignorou a recarga")
		assert(
			teacher:GetAttribute("Cd_VirarRapido") > workspace:GetServerTimeNow() + 10,
			"Recarga não replicada"
		)
		local teacherRoot = teacher.Character:WaitForChild("HumanoidRootPart")
		local studentRoot = student.Character:WaitForChild("HumanoidRootPart")
		studentRoot.CFrame = teacherRoot.CFrame * CFrame.new(0, 0, -5)
		student:SetAttribute("FazendoTarefa", true)
		assert(service.useAbility(teacher, "ChamarAtencao"), "Chamar atenção falhou")
		assert(student:GetAttribute("Atencao") == true, "Aluno não foi atingido")
		assert(student:GetAttribute("FazendoTarefa") == false, "Tarefa não foi interrompida")
		waitUntil(function()
			return student:GetAttribute("Atencao") == false
		end, 6, "fim do efeito de atenção")
		local humanoid = student.Character:WaitForChild("Humanoid")
		local normal = humanoid.WalkSpeed
		assert(not service.useAbility(teacher, "Corrida"), "Professor usou a corrida")
		assert(service.useAbility(student, "Corrida"), "Corrida falhou")
		assert(humanoid.WalkSpeed > normal * 1.4, "Corrida não aumentou a velocidade")
		assert(student:GetAttribute("Correndo") == true, "Atributo Correndo ausente")
		assert(not service.useAbility(student, "Corrida"), "Corrida ignorou a recarga")
		waitUntil(function()
			return student:GetAttribute("Correndo") == false
		end, 8, "fim da corrida")
		assert(math.abs(humanoid.WalkSpeed - normal) < 0.1, "Velocidade não voltou")
		teacherRoot.Anchored, studentRoot.Anchored = true, true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		student.Character:PivotTo(CFrame.new(0, 6, -55))
		task.wait(0.4)
		student:SetAttribute("FazendoTarefa", true)
		assert(service.useAbility(student, "Distracao"), "Distração falhou")
		assert(teacher:GetAttribute("Distraido") == true, "Professor não foi distraído")
		assert(workspace.MapaAtivo:FindFirstChild("Distracao"), "Marcador do barulho ausente")
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou com o professor distraído")
		waitUntil(function()
			return teacher:GetAttribute("Distraido") == false
		end, 6, "fim da distração")
		student:SetAttribute("FazendoTarefa", true)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 1, "Flagrante não voltou após a distração")
		-- Vigia: o colega de vigia por perto evita o flagrante, uma única vez.
		local lookout = students[2]
		assert(lookout, "Faltou um segundo aluno para a vigia")
		lookout.Character:PivotTo(CFrame.new(4, 6, -55))
		task.wait(0.4)
		assert(not service.useAbility(teacher, "Vigiar"), "Professor usou a vigia")
		assert(service.useAbility(lookout, "Vigiar"), "Vigia falhou")
		assert(lookout:GetAttribute("Vigiando") == true, "Atributo Vigiando ausente")
		student:SetAttribute("FazendoTarefa", true)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 1, "Vigia não evitou o flagrante")
		assert(student:GetAttribute("Avisado") == true, "Colega não foi avisado")
		assert(lookout:GetAttribute("Vigiando") == false, "Vigia não terminou após salvar")
		student:SetAttribute("FazendoTarefa", true)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 2, "Segundo flagrante deveria valer")
		-- Inspeção de mochila: errar deixa o professor sem graça; acertar (provas) dá advertência.
		teacherRoot.CFrame = CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(4, 6, -65))
		lookout.Character:PivotTo(CFrame.new(4, 6, -65))
		task.wait(0.4)
		require(game.ReplicatedStorage.Shared.AbilityDefinitions).Defs.Inspecionar.Cooldown = 1
		lookout:SetAttribute("Suspeito", nil)
		assert(not service.useAbility(lookout, "Inspecionar"), "Aluno usou a inspeção")
		assert(service.useAbility(teacher, "Inspecionar"), "Inspeção falhou")
		assert(lookout:GetAttribute("Advertencias") == 0, "Inspeção sem provas deu advertência")
		assert(teacher:GetAttribute("Distraido") == true, "Professor não ficou sem graça")
		waitUntil(function()
			return teacher:GetAttribute("Distraido") == false and teacher:GetAttribute("Cd_Inspecionar") < workspace:GetServerTimeNow()
		end, 6, "fim do constrangimento")
		lookout:SetAttribute("Suspeito", os.clock())
		assert(service.useAbility(teacher, "Inspecionar"), "Inspeção com provas falhou")
		assert(lookout:GetAttribute("Advertencias") == 1, "Inspeção com provas não deu advertência")
		assert(lookout:GetAttribute("Suspeito") == nil, "Provas não foram apreendidas")
	elseif testName == "WorstStudents:random" then
		local counts = { TarefaBolinha = 0, TarefaCola = 0, TarefaCadeira = 0 }
		for _, object in map:GetDescendants() do
			if object:IsA("ProximityPrompt") and counts[object.Name] then
				counts[object.Name] += 1
			end
		end
		assert(counts.TarefaBolinha == 4, "Quantidade de bolinhas")
		assert(counts.TarefaCola == 3, "Quantidade de colas")
		assert(counts.TarefaCadeira == 1, "Quantidade de cadeiras")
	elseif testName == "WorstStudents:rate" then
		local student = students[1]
		local service = require(game:GetService("ServerScriptService").Server.GameService)
		config.MAX_STRIKES = 100
		local from = teacher.Character:WaitForChild("HumanoidRootPart")
		local to = student.Character:WaitForChild("HumanoidRootPart")
		from.Anchored, to.Anchored = true, true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		student.Character:PivotTo(CFrame.new(0, 6, -55))
		task.wait(0.4)
		for _ = 1, 50 do
			student:SetAttribute("FazendoTarefa", true)
			service.tryCatch(teacher, student)
		end
		assert(
			student:GetAttribute("Advertencias") > 0 and student:GetAttribute("Advertencias") <= 8,
			"Limite de flagrantes"
		)
	elseif
		testName == "WorstStudents:warning"
		or testName == "WorstStudents:settings"
		or testName == "WorstStudents:media"
		or testName == "WorstStudents:spectate"
		or testName == "WorstStudents:abilityui"
	then
		local response = Instance.new("RemoteEvent")
		response.Name = "TestPhase2Response"
		response.Parent = replicated
		local status
		response.OnServerEvent:Connect(function(player, message)
			if player == students[1] then
				if message == "SEEN" then
					teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -75)))
				else
					status = message
				end
			end
		end)
		if testName == "WorstStudents:warning" then
			local from = teacher.Character:WaitForChild("HumanoidRootPart")
			local to = students[1].Character:WaitForChild("HumanoidRootPart")
			from.Anchored, to.Anchored = true, true
			teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
			students[1].Character:PivotTo(CFrame.new(0, 6, -55))
		end
		if testName == "WorstStudents:spectate" then
			students[1]:SetAttribute("Eliminado", true)
		end
		replicated:SetAttribute("TestPhase2Mode", testName)
		waitUntil(function()
			return status ~= nil
		end, 15, "resposta do cliente")
		assert(status == "PASS", tostring(status))
		if testName == "WorstStudents:abilityui" then
			waitUntil(function()
				return students[1]:GetAttribute("Cd_Distracao") ~= nil
			end, 3, "habilidade usada pelo botão")
		end
	elseif testName == "WorstStudents:hud" then
		local reports = {}
		local roles = {}
		for _, player in players:GetPlayers() do
			roles[player] = player:GetAttribute("Role")
		end
		local event = Instance.new("RemoteEvent")
		event.Name = "TestHudResponse"
		event.Parent = replicated
		event.OnServerEvent:Connect(function(player, phase, title, detail, clock)
			reports[player] = reports[player] or {}
			reports[player][phase] = { title, detail, clock }
		end)
		replicated:SetAttribute("TestHudReady", true)
		waitUntil(function()
			for _, player in players:GetPlayers() do
				if not reports[player] or not reports[player].Playing or not reports[player].Ending then
					return false
				end
			end
			return true
		end, 18, "interface nos dois clientes")
		for _, player in players:GetPlayers() do
			local playing, ending = reports[player].Playing, reports[player].Ending
			assert(string.find(playing[1], "Aula em andamento", 1, true), "Título da partida")
			assert(string.find(playing[2], roles[player], 1, true), "Papel na interface")
			assert(string.find(ending[1], "professor venceu", 1, true), "Resultado na interface")
			assert(type(playing[3]) == "string" and playing[3]:match("^%d+:%d%d$"), "Relógio da partida")
			assert(type(ending[3]) == "string" and ending[3]:match("^%d+:%d%d$"), "Relógio de retorno ao lobby")
		end
	elseif testName == "WorstStudents:click" or testName == "WorstStudents:button" then
		local student = students[1]
		local testResponse = Instance.new("RemoteEvent")
		testResponse.Name = "TestClickResponse"
		testResponse.Parent = replicated
		local clickError, clickInfo
		testResponse.OnServerEvent:Connect(function(player, message)
			if player == teacher then
				if string.sub(message, 1, 5) == "INFO:" then
					clickInfo = message
				else
					clickError = message
				end
			end
		end)
		local teacherRoot = teacher.Character:WaitForChild("HumanoidRootPart")
		local studentRoot = student.Character:WaitForChild("HumanoidRootPart")
		teacherRoot.Anchored = true
		studentRoot.Anchored = true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		student.Character:PivotTo(CFrame.new(0, 6, -55))
		student:SetAttribute("FazendoTarefa", true)
		replicated:SetAttribute(
			"TestClickMode",
			if testName == "WorstStudents:button" then "button" else "click"
		)
		replicated:SetAttribute("TestClickUserId", student.UserId)
		local deadline = os.clock() + 15
		repeat
			task.wait(0.1)
		until student:GetAttribute("Advertencias") == 1 or clickError ~= nil or os.clock() > deadline
		assert(not clickError, "Falha ao simular clique: " .. tostring(clickError))
		assert(student:GetAttribute("Advertencias") == 1, "Clique não registrado. " .. tostring(clickInfo))
	elseif testName == "WorstStudents:catch" then
		local student = students[1]
		local service = require(game:GetService("ServerScriptService").Server.GameService)
		local teacherRoot = teacher.Character:WaitForChild("HumanoidRootPart")
		local studentRoot = student.Character:WaitForChild("HumanoidRootPart")
		teacherRoot.Anchored = true
		studentRoot.Anchored = true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		student.Character:PivotTo(CFrame.new(0, 6, -55))
		task.wait(0.5)
		student:SetAttribute("FazendoTarefa", false)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou aluno parado")
		student:SetAttribute("FazendoTarefa", true)
		teacher:SetAttribute("DeCostas", true)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou enquanto escrevia")
		teacher:SetAttribute("DeCostas", false)
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -75)))
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou aluno atrás do professor")
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		local wall = Instance.new("Part")
		wall.Size, wall.Position, wall.Anchored = Vector3.new(8, 10, 1), Vector3.new(0, 6, -60), true
		wall.Parent = workspace
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou através da parede")
		wall:Destroy()
		for count = 1, config.MAX_STRIKES do
			student:SetAttribute("FazendoTarefa", true)
			service.tryCatch(teacher, student)
			assert(student:GetAttribute("Advertencias") == count, "Flagrante válido não contou")
			if count == 1 then
				local humanoid = student.Character:FindFirstChildOfClass("Humanoid")
				if humanoid.RigType == Enum.HumanoidRigType.R15 then
					local found = false
					for _, track in humanoid:FindFirstChildOfClass("Animator"):GetPlayingAnimationTracks() do
						if
							track.Animation
							and track.Animation.AnimationId == config.ANIMATIONS.Caught
							and track.IsPlaying
						then
							found = true
						end
					end
					assert(found, "Animação de flagra")
				end
			end
		end
		assert(student:GetAttribute("Eliminado"), "Aluno não foi à diretoria")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 5, "vitória por flagrantes")
		assert(replicated:GetAttribute("RoundWinner") == "Teacher", "Vitória do professor")
	elseif testName == "WorstStudents:progress" then
		-- Fase 4: moedas, vitórias, leaderstats, loja e persistência após reconexão (armazenamento em memória).
		local server = game:GetService("ServerScriptService").Server
		local service = require(server.GameService)
		local data = require(server.DataService)
		local shop = require(server.ShopService)
		local rewards = config.REWARDS
		local memory = data.memoryStore()
		for _, player in { teacher, students[1] } do
			data.release(player) -- salva no armazenamento original antes da troca
		end
		data.setStore(memory)
		for _, player in { teacher, students[1] } do
			data.load(player)
			assert(data.isPersistent(player), "Perfil não carregou no armazenamento de teste")
			assert(data.get(player).Coins == 0, "Perfil novo deveria começar sem moedas")
		end
		assert(teacher:FindFirstChild("leaderstats") and teacher.leaderstats:FindFirstChild("Moedas"), "Leaderstats ausente")
		local student = students[1]
		teacher.Character.HumanoidRootPart.Anchored = true
		student.Character.HumanoidRootPart.Anchored = true
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, -65), Vector3.new(0, 6, -55)))
		student.Character:PivotTo(CFrame.new(0, 6, -55))
		task.wait(0.5)
		for _ = 1, config.MAX_STRIKES do
			student:SetAttribute("FazendoTarefa", true)
			service.tryCatch(teacher, student)
		end
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 5, "vitória por flagrantes")
		task.wait(0.5)
		local expected = rewards.Catch * config.MAX_STRIKES + rewards.Participation + rewards.Win
		local profile = data.get(teacher)
		assert(profile.Coins == expected, `Moedas do professor: {profile.Coins} (esperado {expected})`)
		assert(profile.Wins == 1 and profile.Catches == config.MAX_STRIKES and profile.Games == 1, "Estatísticas do professor")
		assert(teacher:GetAttribute("MoedasRodada") == expected, "Resumo da partida diferente do saldo")
		assert(teacher.leaderstats["Moedas"].Value == expected and teacher.leaderstats["Vitórias"].Value == 1, "Leaderstats desatualizado")
		assert(data.get(student).Coins == rewards.Participation and data.get(student).Wins == 0, "Moedas do aluno")
		-- Loja: item barato compra, item caro recusa, pedido inválido recusa.
		local cheap, pricey = nil, nil
		for _, item in require(replicated.Shared.CosmeticDefinitions).Items do
			if item.Slot == "Chapeu" and (not cheap or item.Price < cheap.Price) then
				cheap = item
			end
			if not pricey or item.Price > pricey.Price then
				pricey = item
			end
		end
		assert(cheap.Price <= expected and pricey.Price > expected - cheap.Price, "Preços do catálogo não servem para o teste")
		assert(shop.request(teacher, "Comprar", cheap.Id).Ok, "Compra válida recusada")
		task.wait(0.4)
		assert(not shop.request(teacher, "Comprar", "ItemQueNaoExiste").Ok, "Item inexistente aceito")
		task.wait(0.4)
		assert(not shop.request(teacher, "Comprar", pricey.Id).Ok, "Compra sem saldo aceita")
		task.wait(0.4)
		assert(not shop.request(teacher, "Equipar", pricey.Id).Ok, "Equipou item que não tem")
		local balance = expected - cheap.Price
		assert(data.get(teacher).Coins == balance, "Saldo após compra")
		local hat = teacher.Character:FindFirstChild("Cosmetico_Chapeu")
		assert(hat and hat:GetAttribute("Cosmetico") == cheap.Id, "Cosmético não apareceu no personagem")
		-- Reconexão com duas falhas do DataStore: as novas tentativas recuperam os dados.
		data.release(teacher)
		assert(data.get(teacher) == nil, "Perfil não foi liberado")
		memory.failures = 2
		data.load(teacher)
		local reloaded = data.get(teacher)
		assert(data.isPersistent(teacher), "Novas tentativas não recuperaram o perfil")
		assert(reloaded.Coins == balance and reloaded.Owned[cheap.Id] and reloaded.Equipped.Chapeu == cheap.Id, "Dados não persistiram após reconexão")
		assert(reloaded.Wins == 1, "Vitórias não persistiram")
		local catalog = require(replicated.Shared.CosmeticDefinitions)
		for _, item in catalog.Items do
			if item.Emote then
				continue -- emotes não têm peças no personagem
			end
			local modelName = "Cosmetico_" .. item.Slot
			local previousModel = student.Character:FindFirstChild(modelName)
			local attachmentName = catalog.Attachments[item.Slot]
			local anchor = student.Character:FindFirstChild(attachmentName, true)
			assert(anchor, "Encaixe ausente no personagem: " .. attachmentName)
			data.update(student, function(profile)
				profile.Coins += item.Price
			end)
			assert(shop.request(student, "Comprar", item.Id).Ok, "Compra recusada: " .. item.Id)
			local model = student.Character:FindFirstChild(modelName)
			assert(model and model:GetAttribute("Cosmetico") == item.Id, "Cosmético ausente: " .. item.Id)
			assert(#model:GetChildren() == #item.Pieces, "Peças ausentes no personagem: " .. item.Id)
			for index, spec in item.Pieces do
				local part = model:FindFirstChild("Peca" .. index)
				local weld = part and part:FindFirstChildOfClass("WeldConstraint")
				assert(weld and weld.Part1 == anchor.Parent and not part.Anchored and not part.CanCollide, "Encaixe incorreto: " .. item.Id)
				assert((part.Position - (anchor.WorldCFrame * spec.Offset).Position).Magnitude < 0.05, "Posição incorreta: " .. item.Id)
				if spec.Mesh then
					local template = replicated.Shared.CosmeticMeshes[spec.Mesh.Template]
					assert(part:IsA("MeshPart") and part.MeshId == template.MeshId and part.TextureID == (spec.Mesh.TextureId or ""), "Malha equipada incorreta: " .. item.Id)
				end
			end
			assert(not previousModel or not previousModel.Parent, "O cosmético anterior ficou no avatar")
			task.wait(0.4)
		end
		-- Trava de sessão: outro servidor com o jogador impede salvar por cima.
		memory.values["Jogador_" .. teacher.UserId].Lock = { JobId = "outro-servidor", Time = os.time() }
		assert(not data.save(teacher, false), "Salvou por cima de outro servidor")
	else
		error("Cenário desconhecido: " .. testName)
	end
end)
studio:EndTest(if ok then "PASS: " .. testName else "FAIL: " .. tostring(err))
