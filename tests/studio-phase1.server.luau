-- Executar apenas como Script temporário no StudioTestService; não incluído no jogo publicado.
local studio = game:GetService("StudioTestService")
local testName = studio:GetTestArgs()
if type(testName) ~= "string" or not string.match(testName, "^WorstStudents:") then
	return
end
local replicated = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local config = require(replicated:WaitForChild("Shared"):WaitForChild("Config"))
config.LOBBY_DURATION = 3
config.ROUND_DURATION = if testName == "WorstStudents:round"
		or testName == "WorstStudents:round3"
		or testName == "WorstStudents:hud"
	then 6
	else 25
config.ENDING_DURATION = 3
if testName == "WorstStudents:marathon" then
	config.LOBBY_DURATION = 1
	config.ENDING_DURATION = 1
end
if testName == "WorstStudents:task" or testName == "WorstStudents:marathon" then
	config.TASK_GOAL = 1
end

local function waitUntil(condition, seconds, description)
	local deadline = os.clock() + seconds
	repeat
		if condition() then
			return
		end
		task.wait(0.1)
	until os.clock() > deadline
	error("Tempo esgotado: " .. description)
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
	elseif testName == "WorstStudents:task" then
		students[1].Character:PivotTo(CFrame.new(prompt.Parent.Position + Vector3.new(0, 3, 0)))
		replicated:SetAttribute("TestTaskReady", true)
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 20, "vitória por tarefa")
		assert(replicated:GetAttribute("TasksDone") == 1, "Tarefa não contabilizada")
		assert(replicated:GetAttribute("RoundWinner") == "Students", "Vitória dos alunos")
	elseif testName == "WorstStudents:board" then
		local board = map:FindFirstChild("Lousa", true)
		teacher.Character:PivotTo(CFrame.new(board.Position + Vector3.new(0, -3, 3)))
		replicated:SetAttribute("TestBoardReady", true)
		waitUntil(function()
			return teacher:GetAttribute("DeCostas") == true
		end, 10, "professor escrevendo")
		waitUntil(function()
			return teacher:GetAttribute("DeCostas") == false
		end, 10, "professor parou de escrever")
	elseif testName == "WorstStudents:hud" then
		local reports = {}
		local roles = {}
		for _, player in players:GetPlayers() do
			roles[player] = player:GetAttribute("Role")
		end
		local event = Instance.new("RemoteEvent")
		event.Name = "TestHudResponse"
		event.Parent = replicated
		event.OnServerEvent:Connect(function(player, phase, title, detail)
			reports[player] = reports[player] or {}
			reports[player][phase] = { title, detail }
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
		end
	elseif testName == "WorstStudents:click" then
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
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, 45), Vector3.new(0, 6, 55)))
		student.Character:PivotTo(CFrame.new(0, 6, 55))
		student:SetAttribute("FazendoTarefa", true)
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
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, 45), Vector3.new(0, 6, 55)))
		student.Character:PivotTo(CFrame.new(0, 6, 55))
		task.wait(0.5)
		student:SetAttribute("FazendoTarefa", false)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou aluno parado")
		student:SetAttribute("FazendoTarefa", true)
		teacher:SetAttribute("DeCostas", true)
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou enquanto escrevia")
		teacher:SetAttribute("DeCostas", false)
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, 45), Vector3.new(0, 6, 35)))
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou aluno atrás do professor")
		teacher.Character:PivotTo(CFrame.lookAt(Vector3.new(0, 6, 45), Vector3.new(0, 6, 55)))
		local wall = Instance.new("Part")
		wall.Size, wall.Position, wall.Anchored = Vector3.new(8, 10, 1), Vector3.new(0, 6, 50), true
		wall.Parent = workspace
		service.tryCatch(teacher, student)
		assert(student:GetAttribute("Advertencias") == 0, "Flagrou através da parede")
		wall:Destroy()
		for count = 1, config.MAX_STRIKES do
			student:SetAttribute("FazendoTarefa", true)
			service.tryCatch(teacher, student)
			assert(student:GetAttribute("Advertencias") == count, "Flagrante válido não contou")
		end
		assert(student:GetAttribute("Eliminado"), "Aluno não foi à diretoria")
		waitUntil(function()
			return replicated:GetAttribute("RoundState") == "Ending"
		end, 5, "vitória por flagrantes")
		assert(replicated:GetAttribute("RoundWinner") == "Teacher", "Vitória do professor")
	else
		error("Cenário desconhecido: " .. testName)
	end
end)
studio:EndTest(if ok then "PASS: " .. testName else "FAIL: " .. tostring(err))
