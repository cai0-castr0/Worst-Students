--!nonstrict
-- Regras da rodada são verificadas no servidor, inclusive tarefas e flagrantes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local TaskDefinitions = require(ReplicatedStorage.Shared.TaskDefinitions)
local AbilityDefinitions = require(ReplicatedStorage.Shared.AbilityDefinitions)
local MinigameRules = require(ReplicatedStorage.Shared.MinigameRules)
local MapService = require(script.Parent.MapService)
local BotService = require(script.Parent.BotService)
local Uniform = require(script.Parent.Uniform)
local CollectionService = game:GetService("CollectionService")

local GameService = {}
-- Ouvintes de estatísticas (Fase 4: moedas, insígnias, analytics). Recebem (tipo, jogador, valor).
local statListeners = {}
function GameService.onStat(callback)
	table.insert(statListeners, callback)
end
local function emitStat(kind, player, value)
	for _, callback in statListeners do
		task.spawn(callback, kind, player, value)
	end
end
local feedback = Instance.new("RemoteEvent")
feedback.Name = "GameFeedback"
feedback.Parent = ReplicatedStorage
local abilityRequest = Instance.new("RemoteEvent")
abilityRequest.Name = "UseAbility"
abilityRequest.Parent = ReplicatedStorage
-- Teclado e controle: Q/X e R/Y (cada InputAction com um binding por dispositivo).
local abilityContext = Instance.new("InputContext")
abilityContext.Name = "Habilidades"
abilityContext.Parent = ReplicatedStorage
for slot, keys in
	{
		{ Enum.KeyCode.Q, Enum.KeyCode.ButtonX },
		{ Enum.KeyCode.R, Enum.KeyCode.ButtonY },
		{ Enum.KeyCode.F, Enum.KeyCode.ButtonB },
	}
do
	local action = Instance.new("InputAction")
	action.Name = "Habilidade" .. slot
	action.Type = Enum.InputActionType.Bool
	action.Parent = abilityContext
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
end
-- Minigames: servidor -> cliente: "Iniciar", id, tipo, dados; cliente -> servidor: id, resposta.
local minigameEvent = Instance.new("RemoteEvent")
minigameEvent.Name = "Minigame"
minigameEvent.Parent = ReplicatedStorage
local hideExit = Instance.new("RemoteEvent")
hideExit.Name = "HideExit"
hideExit.Parent = ReplicatedStorage
local catchRequest = Instance.new("RemoteEvent")
catchRequest.Name = "RequestCatch"
catchRequest.Parent = ReplicatedStorage
local participants = {}
local attentionUntil = {}
local abilityReady = {}
local noteSafeUntil = {} -- [aluno] = os.clock() até quando o bilhete não o entrega (salvo pela vigia)
local lookouts = {} -- [vigia] = { at = posição, token }: quem está de vigia
local taskPoints = {}
local hidden = {} -- [jogador] = { saved, original }: quem está escondido
local hideReady = {} -- [jogador] = os.clock() em que pode se esconder de novo
local boardPoint = nil
local activeMap = nil
local entranceUntil = 0
-- Fases (aulas em sequência): só o mapa com a pasta Fases usa; stage == nil nos demais.
local stageInfo = {}
local stage = nil
local stageScore = 0
local mapGoal = 0 -- meta de pontos dos mapas sem aulas
local cleared = false
local boards = {}
local gymCourt = nil
local gymSprintRoot = nil
local gymSprintUntil = 0
local gymContacts = {}
local gymProtectedUntil = {}
local noise = nil -- último barulho { position, at }: o professor-bot investiga
local zones = {} -- zonas temporárias: fumaça (esconde) e poça (atrasa o professor)
local speedBase = {} -- [humanoid] = velocidade original do professor
local note = { part = nil, holder = nil, passes = 0, token = 0, seen = {} } -- bilhete (3.13); seen = quem já o teve
local spawnNote, clearNote -- definidas depois de addScore
local addScore -- definida depois de unhide (usa as funções de baixo)

-- Fase de uma peça do mapa (atributo Fase no próprio objeto ou em um ancestral).
local function stageOf(instance)
	local current = instance
	while current and current ~= activeMap do
		local value = current:GetAttribute("Fase")
		if value then
			return value
		end
		current = current.Parent
	end
	return nil
end

local function entering()
	return os.clock() < entranceUntil
end
local connections = {}
local active = false
local teacher = nil
local score = 0
local catches = 0
local started = {}
local requests = {}
local animations = {}

local function stopAnimation(player, kind)
	local tracks = animations[player]
	local track = tracks and tracks[kind]
	if track then
		track:Stop(0.1)
		track:Destroy()
		tracks[kind] = nil
	end
end

local function playAnimation(player, kind, looped)
	stopAnimation(player, kind)
	local animationId = Config.ANIMATIONS[kind]
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if
		not animationId
		or animationId == ""
		or not animator
		or humanoid.RigType ~= Enum.HumanoidRigType.R15
	then
		return
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = animationId
	local ok, track = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	animation:Destroy()
	if not ok then
		warn(`[Animação] {kind}: {track}`)
		return
	end
	track.Looped = looped
	track.Priority = Enum.AnimationPriority.Action
	animations[player] = animations[player] or {}
	animations[player][kind] = track
	track:Play(0.1)
end

-- Bots são tabelas; jogadores reais são Instances.
local function isBot(player)
	return type(player) == "table"
end

local function notify(player, name)
	if not isBot(player) then
		feedback:FireClient(player, name)
	end
end

-- Gesto curto: o cliente anima (ProceduralAnimator); a hora evita repetir o mesmo gesto como igual.
local function gesture(player, name)
	player:SetAttribute("Gesto", `{name}|{os.clock()}`)
end

-- Limita pedidos por jogador sem interferir em quem tenta interagir normalmente.
local function allowRequest(player, action)
	local now = os.clock()
	local key = tostring(player.UserId) .. ":" .. action
	local bucket = requests[key]
	if not bucket or now - bucket.start >= 1 then
		bucket = { start = now, count = 0 }
		requests[key] = bucket
	end
	bucket.count += 1
	return bucket.count <= 8
end

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(connections, connection)
	return connection
end

local function connected(player)
	return player and player.Parent == Players
end

local function eligible(player, role)
	return active
		and connected(player)
		and participants[player]
		and player:GetAttribute("Role") == role
		and not player:GetAttribute("Eliminado")
end

local function endLookout(player)
	lookouts[player] = nil
	if connected(player) then
		player:SetAttribute("Vigiando", false)
	end
end

-- Quem acabou de concluir uma tarefa leva "provas" por um tempo; a inspeção só acerta esses.
local function markSuspect(player)
	local token = os.clock()
	player:SetAttribute("Suspeito", token)
	task.delay(AbilityDefinitions.Defs.Inspecionar.SuspectTime, function()
		if connected(player) and player:GetAttribute("Suspeito") == token then
			player:SetAttribute("Suspeito", nil)
		end
	end)
end

local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

local function inGymCourt(position)
	local offset = gymCourt.CFrame:PointToObjectSpace(position)
	local half = gymCourt.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

local function contactClass()
	return gymCourt ~= nil and stage ~= nil and stageInfo[stage].kind == "EducacaoFisica"
end

local function near(player, part, distance)
	local characterRoot = root(player)
	return characterRoot and (characterRoot.Position - part.Position).Magnitude <= distance
end

local function setScore()
	if stage then
		local info = stageInfo[stage]
		ReplicatedStorage:SetAttribute("TasksDone", math.min(stageScore, info.goal))
		ReplicatedStorage:SetAttribute("TasksGoal", info.goal)
	else
		ReplicatedStorage:SetAttribute("TasksDone", score)
		ReplicatedStorage:SetAttribute("TasksGoal", mapGoal)
	end
	ReplicatedStorage:SetAttribute("Catches", catches)
	local remaining = 0
	for player in participants do
		if eligible(player, "Aluno") then
			remaining += 1
		end
	end
	ReplicatedStorage:SetAttribute("StudentsRemaining", remaining)
end

local function resetPlayer(player)
	player:SetAttribute("Role", "Espectador")
	player:SetAttribute("Advertencias", 0)
	player:SetAttribute("FazendoTarefa", false)
	player:SetAttribute("DeCostas", false)
	player:SetAttribute("Eliminado", false)
	player:SetAttribute("Atencao", false)
	player:SetAttribute("Distraido", false)
	player:SetAttribute("Escondido", false)
	player:SetAttribute("EscondidoAte", nil)
	player:SetAttribute("Cd_Esconder", nil)
	player:SetAttribute("Lento", nil)
	player:SetAttribute("Vigiando", false)
	player:SetAttribute("Suspeito", nil)
	player:SetAttribute("Bilhete", nil)
	player:SetAttribute("JaTeveBilhete", nil)
	player:SetAttribute("Gesto", nil)
	player:SetAttribute("PapelFinal", nil)
	lookouts[player] = nil
	for id in AbilityDefinitions.Defs do
		player:SetAttribute("Cd_" .. id, nil)
	end
	player.Team = nil
	player.Neutral = true
end

local function team(name, color)
	local existing = Teams:FindFirstChild(name)
	if existing and existing:IsA("Team") then
		return existing
	end
	local result = Instance.new("Team")
	result.Name = name
	result.TeamColor = BrickColor.new(color)
	result.AutoAssignable = false
	result.Parent = Teams
	return result
end

local function clearPath(viewer, target, origin, direction)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = CollectionService:GetTagged("AlunoAmbiente")
	table.insert(ignore, viewer.Character)
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(origin, direction, params)
	return not hit or hit.Instance:IsDescendantOf(target.Character)
end

-- Campo de visão, distância e obstáculos: usado para flagrar e pelos bots.
local function canSee(viewer, target)
	local from, to = root(viewer), root(target)
	if not from or not to or target:GetAttribute("Escondido") then
		return false
	end
	local direction = to.Position - from.Position
	local event = ReplicatedStorage:GetAttribute("EventoAtual")
	local reach = Config.CATCH_DISTANCE * (if event == "Apagao" then Config.BLACKOUT_VISION else 1)
	local minDot = if event == "Chamada" then -1 else Config.CATCH_VIEW_DOT
	if direction.Magnitude < 0.01 or direction.Magnitude > reach then
		return false
	end
	if from.CFrame.LookVector:Dot(direction.Unit) < minDot then
		return false
	end
	if direction.Magnitude > 9 and GameService.inZone("Fumaca", to.Position) then
		return false -- dentro da fumaça só se enxerga de perto
	end
	return clearPath(viewer, target, from.Position, direction)
end

local function giveStrike(catcher, target)
	target:SetAttribute("FazendoTarefa", false)
	target:SetAttribute("Suspeito", nil)
	if note.holder == target then
		spawnNote(Config.NOTE_RESPAWN) -- bilhete confiscado
	end
	started[target] = nil
	stopAnimation(target, "Task")
	playAnimation(target, "Caught", false)
	gesture(catcher, "Flagrar")
	gesture(target, "Pego")
	local strikes = (target:GetAttribute("Advertencias") or 0) + 1
	target:SetAttribute("Advertencias", strikes)
	catches += 1
	if strikes >= Config.MAX_STRIKES then
		target:SetAttribute("Eliminado", true)
		MapService.office(target)
	end
	notify(catcher, "Caught")
	notify(target, "Caught")
	emitStat("Catch", catcher, target)
	setScore()
end

local function resolveCatch(catcher, target)
	-- Vigia (3.13): um colega de vigia por perto avisa a tempo; gasta a vigia e evita a advertência.
	local targetRoot = root(target)
	for lookout in lookouts do
		if
			lookout ~= target
			and eligible(lookout, "Aluno")
			and targetRoot
			and (root(lookout) and (root(lookout).Position - targetRoot.Position).Magnitude <= AbilityDefinitions.Defs.Vigiar.Radius)
		then
			endLookout(lookout)
			noteSafeUntil[target] = os.clock() + AbilityDefinitions.Defs.Vigiar.NoteGrace
			for _, point in taskPoints do
				point.cancel(target)
			end
			target:SetAttribute("FazendoTarefa", false)
			started[target] = nil
			stopAnimation(target, "Task")
			target:SetAttribute("Avisado", true)
			task.delay(1.5, function()
				if connected(target) then
					target:SetAttribute("Avisado", false)
				end
			end)
			notify(target, "Bell")
			notify(lookout, "Bell")
			return
		end
	end
	giveStrike(catcher, target)
end

local function handleCatch(catcher, target)
	if contactClass() or not eligible(catcher, "Professor") or not eligible(target, "Aluno") then
		return
	end
	if not allowRequest(catcher, "flagras") then
		return
	end
	if
		entering()
		or catcher:GetAttribute("Distraido")
		or catcher:GetAttribute("DeCostas")
		or not (
			target:GetAttribute("FazendoTarefa")
			or (target:GetAttribute("Bilhete") and (noteSafeUntil[target] or 0) <= os.clock())
		)
	then
		return
	end
	if canSee(catcher, target) then
		resolveCatch(catcher, target)
	end
end

-- A mesma checagem de contato vale para professor humano ou bot.
local function updateGymContacts(teacherRoot, now)
	if not inGymCourt(teacherRoot.Position) then
		table.clear(gymContacts)
		return
	end
	local canTag = not entering() and not teacher:GetAttribute("Distraido") and not teacher:GetAttribute("DeCostas")
	for student in participants do
		local character = eligible(student, "Aluno") and student.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local studentRoot = humanoid and humanoid.Health > 0 and root(student)
		local offset = studentRoot and studentRoot.Position - teacherRoot.Position
		if not offset or offset.Magnitude > Config.GYM_TAG_DISTANCE or not inGymCourt(studentRoot.Position) then
			gymContacts[student] = nil
		elseif
			canTag
			and not student:GetAttribute("Escondido")
			and not gymContacts[student]
			and (gymProtectedUntil[student] or 0) <= now
			and (offset.Magnitude < 0.01 or clearPath(teacher, student, teacherRoot.Position, offset))
		then
			gymContacts[student] = true
			gymProtectedUntil[student] = now + Config.GYM_TAG_GRACE
			resolveCatch(teacher, student)
		end
	end
end

-- API interna do servidor; não aceita pedidos diretos de clientes.
GameService.tryCatch = handleCatch
GameService.noteState = note -- usado nos testes (handlers dos botões do bilhete)
GameService.canSee = canSee

function GameService.teacherPosition()
	local part = teacher and root(teacher)
	return part and part.Position or nil
end
catchRequest.OnServerEvent:Connect(function(player, target)
	if typeof(target) ~= "Instance" then
		return
	end
	if target:IsA("Player") and target.Parent == Players then
		handleCatch(player, target)
	elseif CollectionService:HasTag(target, BotService.TAG) then
		local bot = BotService.fromModel(target)
		if bot then
			handleCatch(player, bot)
		end
	end
end)

local function attachCatch(player)
	local character = player.Character
	if not character or not eligible(player, "Aluno") then
		return
	end
	local detector = Instance.new("ClickDetector")
	detector.Name = "FlagrarAluno"
	detector.MaxActivationDistance = if contactClass() then 0 else Config.CATCH_DISTANCE
	detector.Parent = character
	connect(detector.MouseClick, function(catcher)
		handleCatch(catcher, player)
	end)
	local marker = Instance.new("BillboardGui")
	marker.Name = "IndicadorBagunca"
	marker.Adornee = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
	marker.Size = UDim2.fromOffset(150, 32)
	marker.StudsOffset = Vector3.new(0, 3, 0)
	marker.Enabled = player:GetAttribute("FazendoTarefa") == true
	marker.Parent = character
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.2
	label.BackgroundColor3 = Color3.fromRGB(205, 64, 48)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "BAGUNÇA!"
	label.Parent = marker
	connect(player:GetAttributeChangedSignal("FazendoTarefa"), function()
		if marker.Parent then
			marker.Enabled = player:GetAttribute("FazendoTarefa") == true
		end
	end)
end

local function setupTask(part, definition)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = definition.Name
	prompt.ActionText = definition.ActionText
	prompt.ObjectText = definition.ObjectText
	local minigame = definition.Minigame
	prompt.HoldDuration = if minigame then 0 else definition.Duration
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("RequiredRole", "Aluno")
	prompt.Parent = part
	local taskStage = stageOf(part)
	prompt.Enabled = taskStage == nil or taskStage == stage
	-- Nas fases, a tarefa da aula atual ganha contorno para ser fácil de achar.
	local glow = nil
	if stage then
		glow = Instance.new("Highlight")
		glow.Name = "Destaque"
		glow.FillTransparency = 1
		glow.OutlineColor = Color3.fromRGB(255, 226, 120)
		glow.OutlineTransparency = 0.25
		glow.DepthMode = Enum.HighlightDepthMode.Occluded
		glow.Enabled = prompt.Enabled
		glow.Adornee = part
		glow.Parent = part
	end
	-- O aluno-bot fica exposto pelo tempo que uma pessoa levaria no minigame.
	local botDuration = math.max(definition.Duration, if minigame then MinigameRules.expectedTime(minigame) else 0)
	local function begin(player)
		if
			not eligible(player, "Aluno")
			or not prompt.Enabled
			or not near(player, part, 10)
			or started[player]
			or player:GetAttribute("Escondido")
			or entering()
			or (attentionUntil[player] or 0) > os.clock()
			or not allowRequest(player, "tarefas")
		then
			return
		end
		local session = {
			prompt = prompt,
			at = os.clock(),
			part = part,
			duration = if minigame then math.max(definition.Duration, minigame.MaxTime) else definition.Duration,
		}
		started[player] = session
		player:SetAttribute("TarefaAtual", definition.Name)
		player:SetAttribute("FazendoTarefa", true)
		playAnimation(player, "Task", true)
		if minigame and not isBot(player) then
			local random = Random.new()
			local data = MinigameRules.generate(minigame, random)
			data.Title = definition.ActionText
			session.challenge = { id = random:NextInteger(1, 1e9), kind = minigame.Kind, data = data }
			minigameEvent:FireClient(player, "Iniciar", session.challenge.id, minigame.Kind, data)
		end
		if definition == TaskDefinitions.Cola then
			noise = { position = part.Position, at = os.clock() }
			for _, listener in Players:GetPlayers() do
				if near(listener, part, 30) then
					feedback:FireClient(listener, "Paper")
				end
			end
		end
	end
	local function cancel(player)
		local session = started[player]
		if session and session.prompt == prompt then
			started[player] = nil
			if connected(player) then
				player:SetAttribute("FazendoTarefa", false)
			end
			stopAnimation(player, "Task")
		end
	end
	local function complete(player)
		started[player] = nil
		player:SetAttribute("FazendoTarefa", false)
		stopAnimation(player, "Task")
		notify(player, "Success")
		markSuspect(player)
		addScore(definition.Points, part, definition)
		emitStat("Task", player, definition.Points)
	end
	local function finish(player)
		local session = started[player]
		if
			not eligible(player, "Aluno")
			or not session
			or session.prompt ~= prompt
			or os.clock() - session.at < (if isBot(player) then botDuration else definition.Duration) - 0.2
			or not near(player, part, 10)
		then
			return
		end
		if minigame and not isBot(player) then
			return -- jogadores reais concluem pelo resultado do minigame
		end
		complete(player)
	end
	-- Resolve a resposta do minigame de um jogador real (o servidor decide).
	local function resolve(player, id, answer)
		local session = started[player]
		local challenge = session and session.challenge
		if not challenge or session.prompt ~= prompt or challenge.id ~= id then
			return
		end
		local elapsed = os.clock() - session.at
		local ok = false
		if eligible(player, "Aluno") and near(player, part, 10) then
			ok = MinigameRules.validate(challenge.kind, challenge.data, answer, elapsed)
		end
		session.challenge = nil
		if ok then
			-- Acertar rápido não encurta a tarefa: o aluno segue exposto até completar a duração dela.
			local remaining = math.max(definition.Duration - elapsed, 0)
			minigameEvent:FireClient(player, "Resultado", id, true, remaining)
			task.delay(remaining, function()
				if started[player] == session and eligible(player, "Aluno") and near(player, part, 10) then
					complete(player)
				end
			end)
		else
			cancel(player)
			notify(player, "Caught")
			minigameEvent:FireClient(player, "Resultado", id, false)
			-- Erro faz barulho: quem está perto escuta.
			noise = { position = part.Position, at = os.clock() }
			for _, listener in Players:GetPlayers() do
				if near(listener, part, 30) then
					notify(listener, "Paper")
				end
			end
		end
	end
	if minigame then
		connect(prompt.Triggered, begin)
	else
		connect(prompt.PromptButtonHoldBegan, begin)
		connect(prompt.PromptButtonHoldEnded, function(player)
			local session = started[player]
			if not session or session.prompt ~= prompt then
				return
			end
			-- Triggered pode chegar após HoldEnded; preserva a sessão por um instante.
			task.delay(0.2, function()
				if started[player] == session then
					cancel(player)
				end
			end)
		end)
		connect(prompt.Triggered, finish)
	end
	table.insert(taskPoints, {
		part = part,
		definition = definition,
		botDuration = botDuration,
		begin = begin,
		finish = finish,
		cancel = cancel,
		resolve = resolve,
		stage = taskStage,
		prompt = prompt,
		glow = glow,
	})
end

local function addBoard(board)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EscreverNoQuadro"
	prompt.ActionText = "Escrever no quadro"
	prompt.ObjectText = "Quadro"
	prompt.HoldDuration = 3
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("RequiredRole", "Professor")
	prompt.Parent = board
	local function begin(player)
		if not eligible(player, "Professor") or entering() or not near(player, board, 12) then
			return
		end
		local characterRoot = root(player)
		if not characterRoot then
			return
		end
		local pos = characterRoot.Position
		characterRoot.CFrame = CFrame.lookAt(pos, Vector3.new(board.Position.X, pos.Y, board.Position.Z))
		player:SetAttribute("DeCostas", true)
		playAnimation(player, "Board", true)
	end
	local function stop(player)
		if connected(player) then
			player:SetAttribute("DeCostas", false)
			stopAnimation(player, "Board")
		end
	end
	connect(prompt.PromptButtonHoldBegan, begin)
	connect(prompt.PromptButtonHoldEnded, stop)
	connect(prompt.Triggered, stop)
	local entry = { part = board, begin = begin, stop = stop, prompt = prompt, stage = stageOf(board) }
	prompt.Enabled = entry.stage == nil or entry.stage == stage
	table.insert(boards, entry)
	if not boardPoint and prompt.Enabled then
		boardPoint = entry
	end
end

local function setupBoard(map)
	for _, descendant in map:GetDescendants() do
		if descendant.Name == "Lousa" and descendant:IsA("BasePart") then
			addBoard(descendant)
		end
	end
end

-- Habilidades (3.3): validação de papel, estado, frequência e recarga; efeitos por habilidade.
local effects = {}

function effects.VirarRapido(player, _, from)
	if boardPoint then
		boardPoint.stop(player)
	end
	local away = if boardPoint then from.Position - boardPoint.part.Position else -from.CFrame.LookVector
	away = Vector3.new(away.X, 0, away.Z)
	if away.Magnitude < 0.1 then
		away = -from.CFrame.LookVector
	end
	from.CFrame = CFrame.lookAt(from.Position, from.Position + away.Unit)
	return true
end

function effects.ChamarAtencao(player, definition, from)
	for student in participants do
		if eligible(student, "Aluno") and near(student, from, definition.Radius) then
			for _, point in taskPoints do
				point.cancel(student)
			end
			student:SetAttribute("FazendoTarefa", false)
			attentionUntil[student] = os.clock() + definition.Duration
			student:SetAttribute("Atencao", true)
			notify(student, "Bell")
			task.delay(definition.Duration, function()
				if (attentionUntil[student] or 0) <= os.clock() + 0.05 and connected(student) then
					student:SetAttribute("Atencao", false)
				end
			end)
		end
	end
	return true
end

-- Inspeção de mochila (3.13): acerta quem tem provas (acabou de fazer tarefa); errar deixa o professor sem graça.
function effects.Inspecionar(player, definition, from)
	if contactClass() then
		return false
	end
	local best, bestDistance = nil, definition.Range
	for student in participants do
		local studentRoot = eligible(student, "Aluno") and not student:GetAttribute("Escondido") and root(student)
		if studentRoot then
			local offset = studentRoot.Position - from.Position
			local distance = offset.Magnitude
			if distance <= bestDistance and (distance < 1.5 or from.CFrame.LookVector:Dot(offset.Unit) > 0.3) then
				best, bestDistance = student, distance
			end
		end
	end
	if not best then
		return false
	end
	if best:GetAttribute("Suspeito") or best:GetAttribute("Bilhete") then
		for _, point in taskPoints do
			point.cancel(best)
		end
		giveStrike(player, best)
	else
		notify(best, "Bell")
		notify(player, "Caught")
		local token = os.clock() + definition.Embarrassed
		player:SetAttribute("Distraido", true)
		player:SetAttribute("DistraidoAte", token)
		task.delay(definition.Embarrassed, function()
			if connected(player) and player:GetAttribute("DistraidoAte") == token then
				player:SetAttribute("Distraido", false)
			end
		end)
	end
	return true
end

function effects.CorridaGinasio(player, definition, from)
	if not contactClass() or not inGymCourt(from.Position) or player:GetAttribute("DeCostas") then
		return false
	end
	gymSprintRoot = from
	gymSprintUntil = os.clock() + definition.Duration
	return true
end

function effects.Vigiar(player, definition, from)
	local session = { at = from.Position }
	lookouts[player] = session
	player:SetAttribute("Vigiando", true)
	notify(player, "Paper")
	task.delay(definition.Duration, function()
		if lookouts[player] == session then
			endLookout(player)
		end
	end)
	return true
end

function effects.Corrida(player, definition, from)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	local original = humanoid.WalkSpeed
	local boosted = original * definition.Boost
	humanoid.WalkSpeed = boosted
	player:SetAttribute("Correndo", true)
	noise = { position = from.Position, at = os.clock() }
	task.delay(definition.Duration, function()
		-- Escondido, a velocidade está guardada: sem isto ele sairia do esconderijo correndo para sempre.
		local record = hidden[player]
		if record and record.saved.WalkSpeed == boosted then
			record.saved.WalkSpeed = original
		end
		if humanoid.Parent and humanoid.WalkSpeed == boosted then
			humanoid.WalkSpeed = original
		end
		if connected(player) then
			player:SetAttribute("Correndo", false)
		end
	end)
	return true
end

function effects.Distracao(player, definition, from)
	local marker = Instance.new("Part")
	marker.Name = "Distracao"
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.new(3, 3, 3)
	marker.Position = from.Position + from.CFrame.LookVector * 4 - Vector3.new(0, 1.5, 0)
	marker.Anchored, marker.CanCollide, marker.CanQuery = true, false, false
	marker.Material = Enum.Material.Neon
	marker.Color = Color3.fromRGB(255, 170, 60)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(120, 34)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.Parent = marker
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(205, 64, 48)
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "BARULHO!"
	label.Parent = gui
	marker.Parent = activeMap or workspace
	game:GetService("Debris"):AddItem(marker, definition.Duration + 1.5)
	noise = { position = marker.Position, at = os.clock() }
	for _, listener in Players:GetPlayers() do
		if near(listener, marker, 40) then
			feedback:FireClient(listener, "Paper")
		end
	end
	if teacher and eligible(teacher, "Professor") and near(teacher, marker, definition.Radius) then
		local token = os.clock()
		teacher:SetAttribute("Distraido", true)
		teacher:SetAttribute("DistraidoAte", token + definition.Duration)
		task.delay(definition.Duration, function()
			if connected(teacher) and teacher:GetAttribute("DistraidoAte") == token + definition.Duration then
				teacher:SetAttribute("Distraido", false)
			end
		end)
	end
	return true
end

-- Esconder-se (3.12): o aluno some da vista, fica parado por um tempo limitado e depois espera a recarga.
local function unhide(player, restore)
	local record = hidden[player]
	if not record then
		return
	end
	hidden[player] = nil
	hideReady[player] = os.clock() + Config.HIDE_COOLDOWN
	if connected(player) then
		player:SetAttribute("Escondido", false)
		player:SetAttribute("EscondidoAte", nil)
		player:SetAttribute("Cd_Esconder", workspace:GetServerTimeNow() + Config.HIDE_COOLDOWN)
	end
	if restore ~= false then
		for instance, transparency in record.original do
			if instance.Parent then
				instance.Transparency = transparency
			end
		end
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = record.saved.WalkSpeed
			humanoid.JumpPower = record.saved.JumpPower
			humanoid.JumpHeight = record.saved.JumpHeight
		end
	end
end

local function publishStage()
	local info = stage and stageInfo[stage]
	ReplicatedStorage:SetAttribute("StageName", info and info.name)
	ReplicatedStorage:SetAttribute("StageHint", info and info.hint)
	ReplicatedStorage:SetAttribute("FlagraPorContato", contactClass())
	ReplicatedStorage:SetAttribute("Stage", stage)
end

-- Troca de aula: toca o sinal, todos vão para a sala da próxima fase.
local function advanceStage()
	if not stage or cleared then
		return
	end
	if stage >= #stageInfo then
		cleared = true
		return
	end
	local nextStage = stage + 1
	entranceUntil = os.clock() + Config.STAGE_TRANSITION
	gymSprintRoot = nil
	table.clear(gymContacts)
	table.clear(gymProtectedUntil)
	for player in participants do
		started[player] = nil
		if connected(player) then
			player:SetAttribute("FazendoTarefa", false)
			player:SetAttribute("DeCostas", false)
			player:SetAttribute("Atencao", false)
		end
		attentionUntil[player] = nil
		stopAnimation(player, "Task")
		stopAnimation(player, "Board")
		unhide(player)
	end
	stage, stageScore = nextStage, 0
	spawnNote(Config.NOTE_RESPAWN / 2)
	if activeMap then
		activeMap:SetAttribute("Fase", nextStage)
	end
	for _, entry in taskPoints do
		entry.prompt.Enabled = entry.stage == nil or entry.stage == nextStage
		if entry.glow then
			entry.glow.Enabled = entry.prompt.Enabled
		end
	end
	boardPoint = nil
	for _, entry in boards do
		local current = entry.stage == nil or entry.stage == nextStage
		entry.prompt.Enabled = current
		if current and not boardPoint then
			boardPoint = entry
		end
	end
	publishStage()
	for player in participants do
		local character = player.Character
		local detector = character and character:FindFirstChild("FlagrarAluno")
		if detector then
			detector.MaxActivationDistance = if contactClass() then 0 else Config.CATCH_DISTANCE
		end
		notify(player, "Bell")
		if not player:GetAttribute("Eliminado") then
			MapService.spawn(player, player:GetAttribute("Role"), player:GetAttribute("RoundSpawnIndex"))
		end
	end
end

-- Zonas temporárias criadas por tarefas: Fumaca (esconde quem está dentro) e Poca (atrasa o professor).
function GameService.inZone(kind, position)
	local now = os.clock()
	for index = #zones, 1, -1 do
		local zone = zones[index]
		if zone.untilAt < now then
			table.remove(zones, index)
		elseif zone.kind == kind and (Vector3.new(position.X, 0, position.Z) - Vector3.new(zone.position.X, 0, zone.position.Z)).Magnitude <= zone.radius then
			return true
		end
	end
	return false
end

local function addZone(kind, position, radius, seconds)
	local visual = Instance.new("Part")
	visual.Name = kind
	visual.Anchored, visual.CanCollide, visual.CanQuery, visual.CanTouch = true, false, false, false
	visual.Position = Vector3.new(position.X, 1.1, position.Z)
	if kind == "Fumaca" then
		visual.Size = Vector3.new(1, 1, 1)
		visual.Transparency = 1
		local smoke = Instance.new("ParticleEmitter")
		smoke.Rate = 18
		smoke.Lifetime = NumberRange.new(3, 4)
		smoke.Speed = NumberRange.new(1, 3)
		smoke.SpreadAngle = Vector2.new(180, 180)
		smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, radius * 0.9), NumberSequenceKeypoint.new(1, radius * 1.4) })
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		smoke.Color = ColorSequence.new(Color3.fromRGB(170, 175, 185))
		smoke.LightInfluence = 0.5
		smoke.Parent = visual
	else
		visual.Shape = Enum.PartType.Cylinder
		visual.Orientation = Vector3.new(0, 0, 90)
		visual.Size = Vector3.new(0.12, radius * 2, radius * 2)
		visual.Color = Color3.fromRGB(240, 170, 60)
		visual.Material = Enum.Material.Glass
		visual.Transparency = 0.35
	end
	visual.Parent = activeMap or workspace
	game:GetService("Debris"):AddItem(visual, seconds)
	table.insert(zones, { kind = kind, position = position, radius = radius, untilAt = os.clock() + seconds })
end

GameService.addZone = addZone

local ZONE_BY_TASK = {
	TarefaExplodir = { "Fumaca", 12, 11 },
	TarefaMisturar = { "Fumaca", 9, 8 },
	TarefaSuco = { "Poca", 8, 12 },
	TarefaGuerraDeComida = { "Poca", 9, 12 },
	TarefaMerenda = { "Poca", 6, 8 },
}

-- Valor flutuante "+N" sobre a tarefa concluída.
local function popup(part, points)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(68, 38)
	gui.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 2, 0)
	gui.AlwaysOnTop = true
	gui.Adornee = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(19, 38, 40)
	label.BackgroundTransparency = 0.08
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 205, 100)
	label.Text = `+{points}`
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = label
	local outline = Instance.new("UIStroke")
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Color = label.TextColor3
	outline.Transparency = 0.25
	outline.Parent = label
	gui.Parent = part
	local TweenService = game:GetService("TweenService")
	local fade = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.45)
	TweenService:Create(gui, TweenInfo.new(1.15, Enum.EasingStyle.Quad), { StudsOffset = gui.StudsOffset + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, fade, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
	TweenService:Create(outline, fade, { Transparency = 1 }):Play()
	game:GetService("Debris"):AddItem(gui, 1.25)
end

function addScore(points, part, definition)
	if part then
		popup(part, points)
		local zone = definition and ZONE_BY_TASK[definition.Name]
		if zone and stage then
			addZone(zone[1], part.Position, zone[2], zone[3])
		end
	end
	score += points
	if stage then
		stageScore += points
		if stageScore >= stageInfo[stage].goal then
			setScore()
			advanceStage()
		end
	end
	setScore()
end

-- Bilhete (3.13): aparece num ponto de tarefa; quem pega e passa a colegas ganha pontos para a turma.
-- Quem carrega o bilhete pode ser flagrado como quem faz bagunça (confisca e dá advertência).
-- Cada aluno recebe o mesmo bilhete uma vez só e precisa segurá-lo um pouco antes de passar:
-- sem isso, dois alunos lado a lado somavam 9 pontos em segundos.
local function dropHolder()
	local holder = note.holder
	note.holder = nil
	if holder then
		if connected(holder) then
			holder:SetAttribute("Bilhete", nil)
		end
		local holderRoot = holder.Character and holder.Character:FindFirstChild("HumanoidRootPart")
		if holderRoot then
			for _, name in { "PassarBilhete", "BilheteMarca" } do
				local item = holderRoot:FindFirstChild(name)
				if item then
					item:Destroy()
				end
			end
		end
	end
end

-- Quantos alunos ainda podem receber este bilhete (bots não pegam bilhetes).
local function receiversLeft()
	local count = 0
	for player in participants do
		if not isBot(player) and not note.seen[player] and eligible(player, "Aluno") then
			count += 1
		end
	end
	return count
end

function clearNote()
	note.token += 1
	dropHolder()
	for player in note.seen do
		if connected(player) then
			player:SetAttribute("JaTeveBilhete", nil)
		end
	end
	note.seen = {}
	if note.part then
		note.part:Destroy()
		note.part = nil
	end
end

local function giveNote(player, passes)
	note.token += 1
	local token = note.token
	if note.part then
		note.part:Destroy()
		note.part = nil
	end
	if note.holder and passes > 0 then
		gesture(note.holder, "Passar")
	end
	dropHolder()
	note.holder, note.passes = player, passes
	note.seen[player] = true
	player:SetAttribute("Bilhete", true)
	player:SetAttribute("JaTeveBilhete", true)
	notify(player, "Paper")
	local holderRoot = root(player)
	if not holderRoot then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PassarBilhete"
	prompt.ActionText = "Pegar o bilhete"
	prompt.ObjectText = "Bilhete secreto"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 7
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("RequiredRole", "Aluno")
	local readyAt = os.clock() + Config.NOTE_PASS_DELAY
	-- O botão só aparece quando o passe é permitido.
	task.delay(Config.NOTE_PASS_DELAY, function()
		if note.token == token and holderRoot.Parent then
			prompt.Parent = holderRoot
		else
			prompt:Destroy()
		end
	end)
	local mark = Instance.new("BillboardGui")
	mark.Name = "BilheteMarca"
	mark.Size = UDim2.fromOffset(90, 26)
	mark.StudsOffset = Vector3.new(0, 4.2, 0)
	mark.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(255, 240, 160)
	label.TextColor3 = Color3.fromRGB(60, 50, 20)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = `Bilhete {passes}/{math.min(Config.NOTE_PASSES, passes + receiversLeft())}`
	label.Parent = mark
	mark.Parent = holderRoot
	note.passHandler = function(other)
		if
			note.token ~= token
			or os.clock() < readyAt
			or note.seen[other]
			or not eligible(player, "Aluno")
			or not eligible(other, "Aluno")
			or player:GetAttribute("Escondido")
			or other:GetAttribute("Escondido")
			or entering()
			or not allowRequest(other, "bilhete")
		then
			return
		end
		local receiver, sender = root(other), root(player)
		if not receiver or not sender or not near(other, sender, 10) then
			return
		end
		local total = passes + 1
		note.seen[other] = true
		if total >= Config.NOTE_PASSES or receiversLeft() == 0 then
			-- Entrega: o bilhete chegou ao destino (ou já passou por toda a turma).
			notify(player, "Success")
			notify(other, "Success")
			spawnNote(Config.NOTE_RESPAWN)
			addScore(Config.NOTE_POINTS + Config.NOTE_BONUS * total, receiver)
		else
			addScore(Config.NOTE_POINTS, receiver)
			-- O ponto pode ter encerrado a aula, que já recolhe o bilhete.
			if note.token == token then
				giveNote(other, total)
			end
		end
	end
	prompt.Triggered:Connect(note.passHandler)
	task.delay(Config.NOTE_HOLD, function()
		if note.token == token and note.holder == player then
			spawnNote(Config.NOTE_RESPAWN) -- ninguém passou a tempo: o bilhete se perde
		end
	end)
end

function spawnNote(delaySeconds)
	clearNote()
	if not Config.NOTE_ENABLED then
		return
	end
	local token = note.token
	task.delay(delaySeconds or 0, function()
		if note.token ~= token or not active or not activeMap then
			return
		end
		-- Sem dois jogadores reais como alunos não há para quem passar: seria só uma armadilha.
		if receiversLeft() < 2 then
			return
		end
		local options = {}
		for _, entry in taskPoints do
			if entry.prompt.Enabled and entry.part.Parent then
				table.insert(options, entry.part)
			end
		end
		if #options == 0 then
			return
		end
		local base = options[math.random(#options)]
		local part = Instance.new("Part")
		part.Name = "Bilhete"
		part.Size = Vector3.new(1.6, 0.15, 2)
		part.Anchored, part.CanCollide, part.CanQuery = true, false, true
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(255, 240, 160)
		part.CFrame = CFrame.new(base.Position + Vector3.new(0, base.Size.Y / 2 + 2.2, 0)) * CFrame.Angles(0, math.rad(math.random(360)), 0)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(110, 28)
		gui.StudsOffset = Vector3.new(0, 2, 0)
		gui.AlwaysOnTop = true
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundColor3 = Color3.fromRGB(255, 240, 160)
		text.TextColor3 = Color3.fromRGB(60, 50, 20)
		text.Font = Enum.Font.GothamBold
		text.TextScaled = true
		text.Text = "Bilhete!"
		text.Parent = gui
		gui.Parent = part
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PegarBilhete"
		prompt.ActionText = "Pegar o bilhete"
		prompt.ObjectText = "Bilhete secreto"
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
		part.Parent = activeMap
		note.part = part
		note.takeHandler = function(player)
			if
				note.token == token
				and eligible(player, "Aluno")
				and near(player, part, 11)
				and not player:GetAttribute("Escondido")
				and not entering()
			then
				giveNote(player, 0)
			end
		end
		prompt.Triggered:Connect(note.takeHandler)
	end)
end

local hideSpots = {} -- peças do mapa em que dá para se esconder

local function hide(player, spot)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not eligible(player, "Aluno")
		or not humanoid
		or hidden[player]
		or entering()
		or (hideReady[player] or 0) > os.clock()
		or not near(player, spot, 9)
		or not allowRequest(player, "esconder")
	then
		return
	end
	-- Esconder-se durante uma tarefa a interrompe (sem pontos): é a fuga de emergência.
	local session = started[player]
	if session then
		for _, point in taskPoints do
			if point.part == session.part then
				point.cancel(player)
			end
		end
	end
	local record = {
		saved = { WalkSpeed = humanoid.WalkSpeed, JumpPower = humanoid.JumpPower, JumpHeight = humanoid.JumpHeight },
		original = {},
		spot = spot,
	}
	for _, instance in character:GetDescendants() do
		if (instance:IsA("BasePart") and instance.Name ~= "HumanoidRootPart") or instance:IsA("Decal") then
			record.original[instance] = instance.Transparency
			instance.Transparency = 0.8
		end
	end
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	hidden[player] = record
	player:SetAttribute("Escondido", true)
	player:SetAttribute("EscondidoAte", workspace:GetServerTimeNow() + Config.HIDE_MAX)
	-- Entrar faz barulho: quem está perto ouve.
	noise = { position = spot.Position, at = os.clock() }
	for _, listener in Players:GetPlayers() do
		if listener ~= player and near(listener, spot, Config.HIDE_NOISE_RADIUS) then
			notify(listener, "Paper")
		end
	end
	task.delay(Config.HIDE_MAX, function()
		if hidden[player] == record then
			unhide(player)
		end
	end)
	return true
end

-- O professor procura no esconderijo: quem está ali é puxado para fora (sem advertência por si só).
local function searchSpot(player, spot)
	if not eligible(player, "Professor") or entering() or not near(player, spot, 12) or not allowRequest(player, "procurar") then
		return false
	end
	local found = false
	for student, record in hidden do
		if record.spot == spot then
			found = true
			unhide(student)
			notify(student, "Caught")
		end
	end
	if found then
		notify(player, "Success")
	end
	return found
end

local function setupHide(part, text)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EsconderSe"
	prompt.ActionText = text
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 7
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonR1
	prompt.UIOffset = Vector2.new(0, 70)
	prompt:SetAttribute("RequiredRole", "Aluno")
	prompt.Parent = part
	connect(prompt.Triggered, function(player)
		if hidden[player] then
			unhide(player)
		else
			hide(player, part)
		end
	end)
	local search = Instance.new("ProximityPrompt")
	search.Name = "ProcurarEsconderijo"
	search.ActionText = "Procurar aqui"
	search.ObjectText = ""
	search.HoldDuration = 0.8
	search.MaxActivationDistance = 8
	search.RequiresLineOfSight = false
	search.UIOffset = Vector2.new(0, 70)
	search:SetAttribute("RequiredRole", "Professor")
	search.Parent = part
	connect(search.Triggered, function(player)
		searchSpot(player, part)
	end)
	table.insert(hideSpots, part)
end

hideExit.OnServerEvent:Connect(function(player)
	unhide(player)
end)

local function useAbility(player, id): boolean
	local definition = type(id) == "string" and AbilityDefinitions.Defs[id]
	if not definition or not eligible(player, definition.Role) or entering() or player:GetAttribute("Escondido") then
		return false
	end
	if not allowRequest(player, "habilidade") then
		return false
	end
	abilityReady[player] = abilityReady[player] or {}
	if (abilityReady[player][id] or 0) > os.clock() then
		return false
	end
	local from = root(player)
	if not from or not effects[id](player, definition, from) then
		return false
	end
	local motion = ({ VirarRapido = "Virar", ChamarAtencao = "Chamar", Inspecionar = "Inspecionar", Distracao = "Distrair" })[id]
	if motion then
		gesture(player, motion)
	end
	abilityReady[player][id] = os.clock() + definition.Cooldown
	player:SetAttribute("Cd_" .. id, workspace:GetServerTimeNow() + definition.Cooldown)
	return true
end

GameService.useAbility = useAbility
abilityRequest.OnServerEvent:Connect(function(player, slot)
	if typeof(slot) ~= "number" then
		return
	end
	local id = AbilityDefinitions.forSlot(player:GetAttribute("Role"), math.floor(slot), contactClass())
	if id then
		useAbility(player, id)
	end
end)

-- Interface usada pelos bots; todas as ações passam pelas mesmas validações dos jogadores.
local botApi = {
	active = function()
		return active
	end,
	eligible = eligible,
	taskPoints = function()
		if not stage then
			return taskPoints
		end
		local list = {}
		for _, point in taskPoints do
			if point.stage == nil or point.stage == stage then
				table.insert(list, point)
			end
		end
		return list
	end,
	board = function()
		return boardPoint
	end,
	lastNoise = function()
		return noise
	end,
	teacherPosition = function()
		local part = teacher and root(teacher)
		return part and part.Position or nil
	end,
	teacherLook = function()
		local part = teacher and root(teacher)
		return part and part.CFrame.LookVector or nil
	end,
	tryCatch = handleCatch,
	canSee = canSee,
	hideSpots = function()
		if not stage then
			return hideSpots
		end
		local list = {}
		for _, part in hideSpots do
			local partStage = stageOf(part)
			if partStage == nil or partStage == stage then
				table.insert(list, part)
			end
		end
		return list
	end,
	spotTaken = function(part)
		for _, record in hidden do
			if record.spot == part then
				return true
			end
		end
		return false
	end,
	hide = hide,
	unhide = unhide,
	searchSpot = searchSpot,
	contactClass = contactClass,
	useAbility = useAbility,
	occupied = function(point)
		for _, session in started do
			if session.part == point.part then
				return true
			end
		end
		return false
	end,
	isWatching = function(student)
		return teacher ~= nil
			and eligible(teacher, "Professor")
			and not teacher:GetAttribute("DeCostas")
			and not teacher:GetAttribute("Distraido")
			and canSee(teacher, student)
	end,
	students = function()
		local list = {}
		for player in participants do
			if eligible(player, "Aluno") then
				table.insert(list, player)
			end
		end
		return list
	end,
	patrolPoints = function()
		local list = {}
		local spawns = activeMap and ((stage and stage > 1 and activeMap:FindFirstChild(`Spawns{stage}`)) or activeMap:FindFirstChild("Spawns"))
		if spawns then
			for _, point in spawns:GetChildren() do
				if point:IsA("BasePart") and string.sub(point.Name, 1, 5) == "Aluno" then
					table.insert(list, Vector3.new(point.Position.X, 3, point.Position.Z - 3))
				end
			end
		end
		-- Mapas grandes marcam pontos de patrulha extras (corredor, biblioteca, pátio...).
		local patrol = activeMap and activeMap:FindFirstChild("Patrulha")
		if patrol then
			for _, point in patrol:GetChildren() do
				if point:IsA("BasePart") and (stage == nil or point:GetAttribute("Fase") == nil or point:GetAttribute("Fase") == stage) then
					table.insert(list, point.Position)
				end
			end
		end
		return list
	end,
}

-- Eventos aleatórios: apagão (professor enxerga menos) e chamada surpresa (professor enxerga em volta toda).
local eventRun = 0

local function clearEvent()
	ReplicatedStorage:SetAttribute("EventoAviso", nil)
	ReplicatedStorage:SetAttribute("EventoAtual", nil)
	ReplicatedStorage:SetAttribute("EventoAte", nil)
end

local function startEvents()
	eventRun += 1
	local token = eventRun
	clearEvent()
	if not Config.EVENTS_ENABLED then
		return
	end
	task.spawn(function()
		local random = Random.new()
		local wait = random:NextNumber(Config.EVENT_FIRST_MIN, Config.EVENT_FIRST_MAX)
		while true do
			task.wait(wait)
			if not active or eventRun ~= token then
				return
			end
			local kind = if random:NextNumber() < 0.5 then "Apagao" else "Chamada"
			ReplicatedStorage:SetAttribute("EventoAviso", kind)
			task.wait(Config.EVENT_WARN)
			if not active or eventRun ~= token then
				return
			end
			ReplicatedStorage:SetAttribute("EventoAviso", nil)
			ReplicatedStorage:SetAttribute("EventoAtual", kind)
			ReplicatedStorage:SetAttribute("EventoAte", workspace:GetServerTimeNow() + Config.EVENT_DURATION)
			task.wait(Config.EVENT_DURATION)
			if eventRun ~= token then
				return
			end
			clearEvent()
			wait = random:NextNumber(Config.EVENT_GAP_MIN, Config.EVENT_GAP_MAX)
		end
	end)
end

function GameService.start(players, mapName)
	participants = {}
	started = {}
	requests = {}
	animations = {}
	taskPoints = {}
	hidden = {}
	hideReady = {}
	table.clear(hideSpots)
	boardPoint = nil
	attentionUntil = {}
	noteSafeUntil = {}
	abilityReady = {}
	score, catches = 0, 0
	zones, speedBase = {}, {}
	noise = nil
	boards = {}
	stageInfo, stage, stageScore, cleared = {}, nil, 0, false
	active = true
	local rules = Config.MAP_RULES[mapName]
	mapGoal = rules and rules.Meta or Config.TASK_GOAL
	local map = MapService.load(mapName)
	activeMap = map
	local court = map:FindFirstChild("LimiteQuadra", true)
	gymCourt = if court and court:IsA("BasePart") then court else nil
	gymSprintRoot = nil
	table.clear(gymContacts)
	table.clear(gymProtectedUntil)
	local stageFolder = map:FindFirstChild("Fases")
	if stageFolder then
		local entries = stageFolder:GetChildren()
		table.sort(entries, function(a, b)
			return (a:GetAttribute("Ordem") or 0) < (b:GetAttribute("Ordem") or 0)
		end)
		for _, entry in entries do
			table.insert(stageInfo, {
				name = entry:GetAttribute("Nome") or entry.Name,
				goal = entry:GetAttribute("Meta") or Config.TASK_GOAL,
				hint = entry:GetAttribute("Dica") or "",
				kind = entry:GetAttribute("TipoDeAula"),
			})
		end
		if #stageInfo > 0 then
			stage = 1
			map:SetAttribute("Fase", 1)
		end
	end
	ReplicatedStorage:SetAttribute("StageCount", if stage then #stageInfo else nil)
	publishStage()
	local candidates = players
	if Config.TEACHER_PREFERENCE then
		local filtered = {}
		for _, player in players do
			if isBot(player) == (Config.TEACHER_PREFERENCE == "bot") then
				table.insert(filtered, player)
			end
		end
		if #filtered > 0 then
			candidates = filtered
		end
	end
	teacher = candidates[Random.new():NextInteger(1, #candidates)]
	local teacherTeam, studentTeam = team("Professor", "Bright red"), team("Alunos", "Bright blue")
	local studentIndex = 0
	for _, player in players do
		participants[player] = true
		resetPlayer(player)
		local isTeacher = player == teacher
		local role = if isTeacher then "Professor" else "Aluno"
		player:SetAttribute("Role", role)
		player.Team = if isTeacher then teacherTeam else studentTeam
		player.Neutral = false
		if not isTeacher then
			studentIndex += 1
		end
		player:SetAttribute("RoundSpawnIndex", studentIndex)
		MapService.spawn(player, role, studentIndex)
		attachCatch(player)
		if player.Character then
			if isTeacher then
				Uniform.teacher(player.Character)
			elseif isBot(player) then
				Uniform.bot(player.Character, studentIndex)
			end
		end
		connect(player.CharacterAdded, function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			if not active or not participants[player] then
				return
			end
			player:SetAttribute("FazendoTarefa", false)
			player:SetAttribute("DeCostas", false)
			started[player] = nil
			unhide(player, false)
			stopAnimation(player, "Task")
			stopAnimation(player, "Board")
			stopAnimation(player, "Caught")
			if player:GetAttribute("Eliminado") then
				MapService.office(player)
			else
				MapService.spawn(player, role, player:GetAttribute("RoundSpawnIndex"))
				attachCatch(player)
				if role == "Professor" then
					Uniform.teacher(character)
				end
			end
		end)
	end
	local desks = map:FindFirstChild("Carteiras", true)
	if desks then
		local available = desks:GetChildren()
		local random = Random.new()
		for index = #available, 2, -1 do
			local other = random:NextInteger(1, index)
			available[index], available[other] = available[other], available[index]
		end
		for index, desk in available do
			local top = desk:FindFirstChild("Tampo", true)
			if top and top:IsA("BasePart") then
				if index <= 4 then
					setupTask(top, TaskDefinitions.Bolinha)
				elseif index <= 7 then
					setupTask(top, TaskDefinitions.Cola)
				end
			end
		end
	end
	-- Esconderijos: embaixo de cada carteira (pela cadeira) e qualquer peça marcada com Esconderijo.
	if desks then
		for _, desk in desks:GetChildren() do
			local seat = desk:FindFirstChild("Assento", true)
			if seat and seat:IsA("BasePart") then
				setupHide(seat, "Esconder-se embaixo da carteira")
			end
		end
	end
	for _, instance in map:GetDescendants() do
		if instance:IsA("BasePart") and instance:GetAttribute("Esconderijo") then
			setupHide(instance, instance:GetAttribute("EsconderijoTexto") or "Esconder-se")
		end
	end
	local teacherDesk = map:FindFirstChild("MesaDoProfessor", true)
		or map:FindFirstChild("MesaProfessor", true)
	local teacherTop = teacherDesk
		and (if teacherDesk:IsA("BasePart") then teacherDesk else teacherDesk:FindFirstChild("Tampo", true))
	if teacherTop and teacherTop:IsA("BasePart") then
		setupTask(teacherTop, TaskDefinitions.Cadeira)
	end
	local extras = map:FindFirstChild("PontosExclusivos", true)
	if extras then
		for _, point in extras:GetChildren() do
			local definition = point:IsA("BasePart") and TaskDefinitions[point:GetAttribute("Tarefa")]
			if definition then
				setupTask(point, definition)
			end
		end
	end
	setupBoard(map)
	spawnNote(6)
	connect(minigameEvent.OnServerEvent, function(player, id, answer)
		local session = started[player]
		if not session or not session.challenge or not allowRequest(player, "minigame") then
			return
		end
		for _, point in taskPoints do
			if point.part == session.part and point.resolve then
				if id == "Cancelar" then
					point.cancel(player)
				else
					point.resolve(player, id, answer)
				end
			end
		end
	end)
	local elapsed = 0
	connect(RunService.Heartbeat, function(dt)
		elapsed += dt
		local gym = contactClass()
		if elapsed < (if gym then 0.1 else 0.2) then
			return
		end
		elapsed = 0
		-- A corrida acaba ao sair da quadra, trocar de personagem ou ficar de costas.
		local humanoid = teacher and teacher.Character and teacher.Character:FindFirstChildOfClass("Humanoid")
		local teacherRoot = teacher and root(teacher)
		if humanoid and humanoid.Health > 0 and teacherRoot and eligible(teacher, "Professor") then
			local now = os.clock()
			if
				gymSprintRoot ~= teacherRoot
				or now >= gymSprintUntil
				or not gym
				or not inGymCourt(teacherRoot.Position)
				or teacher:GetAttribute("DeCostas")
			then
				gymSprintRoot = nil
			end
			speedBase[humanoid] = speedBase[humanoid] or humanoid.WalkSpeed
			local slowed = GameService.inZone("Poca", teacherRoot.Position)
			local boost = if gymSprintRoot then AbilityDefinitions.Defs.CorridaGinasio.Boost else 1
			local want = speedBase[humanoid] * (if slowed then 0.45 else 1) * boost
			if math.abs(humanoid.WalkSpeed - want) > 0.05 then
				humanoid.WalkSpeed = want
			end
			teacher:SetAttribute("Lento", slowed)
			if gym then
				updateGymContacts(teacherRoot, now)
			end
		else
			gymSprintRoot = nil
			table.clear(gymContacts)
		end
		for lookout, session in lookouts do
			local lookoutRoot = root(lookout)
			if
				not eligible(lookout, "Aluno")
				or not lookoutRoot
				or lookout:GetAttribute("FazendoTarefa")
				or (lookoutRoot.Position - session.at).Magnitude > AbilityDefinitions.Defs.Vigiar.MoveLimit
			then
				endLookout(lookout)
			end
		end
		for player, session in started do
			if
				not eligible(player, "Aluno")
				or not session.part.Parent
				or not near(player, session.part, 10)
				or os.clock() - session.at > session.duration + 1
			then
				started[player] = nil
				if connected(player) then
					player:SetAttribute("FazendoTarefa", false)
				end
				stopAnimation(player, "Task")
			end
		end
		if
			teacher
			and teacher:GetAttribute("DeCostas")
			and (not connected(teacher) or not boardPoint or not near(teacher, boardPoint.part, 12))
		then
			if connected(teacher) then
				teacher:SetAttribute("DeCostas", false)
			end
			stopAnimation(teacher, "Board")
		end
	end)
	setScore()
end

-- Cena de entrada do professor (se o mapa tiver o ponto Entrada) e início da IA dos bots.
function GameService.entrance()
	local duration = Config.ENTRANCE_DURATION
	local map, actor = activeMap, teacher
	local entry = map and map:FindFirstChild("Entrada", true)
	local door = map and map:FindFirstChild("PortaEntradaProfessor")
	local closed, open
	if door and door:IsA("Model") then
		closed = door:GetPivot()
		open = closed * CFrame.Angles(0, math.rad(door:GetAttribute("AnguloAberta") or 96), 0)
	else
		door = nil
	end
	local character = actor and actor.Character
	local teacherRoot = character and root(actor)
	if duration > 0 and entry and entry:IsA("BasePart") and teacherRoot then
		entranceUntil = math.huge
		local anchored = teacherRoot.Anchored
		local final = teacherRoot.CFrame
		local intermediate = map:FindFirstChild("EntradaSala", true)
		local function atRootHeight(position)
			return Vector3.new(position.X, final.Position.Y, position.Z)
		end
		local start = atRootHeight(entry.Position)
		local middle = if intermediate and intermediate:IsA("BasePart") then atRootHeight(intermediate.Position)
			else Vector3.new(start.X, start.Y, final.Position.Z + 4)
		local firstLeg, lastLeg = middle - start, final.Position - middle
		local firstLength, lastLength = firstLeg.Magnitude, lastLeg.Magnitude
		local firstFraction = firstLength / math.max(firstLength + lastLength, 0.01)
		local firstFacing = if firstLength > 0.01 then firstLeg.Unit elseif lastLength > 0.01 then lastLeg.Unit else final.LookVector
		local lastFacing = if lastLength > 0.01 then lastLeg.Unit else firstFacing
		local doorDuration = if door then duration * 0.15 else 0
		teacherRoot.Anchored = true
		teacherRoot.CFrame = CFrame.lookAlong(start, firstFacing)
		ReplicatedStorage:SetAttribute("Cutscene", "Entrada")
		local elapsed, walking = 0, false
		while active and activeMap == map and connected(actor) and actor.Character == character and teacherRoot.Parent do
			if elapsed < doorDuration then
				local alpha = elapsed / doorDuration
				door:PivotTo(closed:Lerp(open, 1 - (1 - alpha) ^ 2))
			else
				if not walking then
					if door then
						door:PivotTo(open)
					end
					playAnimation(actor, "Walk", true)
					walking = true
				end
				local progress = math.min((elapsed - doorDuration) / (duration - doorDuration), 1)
				if progress < firstFraction then
					teacherRoot.CFrame = CFrame.lookAlong(start:Lerp(middle, progress / firstFraction), firstFacing)
				else
					local alpha = (progress - firstFraction) / math.max(1 - firstFraction, 0.0001)
					teacherRoot.CFrame = CFrame.lookAlong(middle:Lerp(final.Position, alpha), lastFacing)
				end
			end
			if elapsed >= duration then
				break
			end
			elapsed += RunService.Heartbeat:Wait()
		end
		if teacherRoot.Parent then
			if active and activeMap == map then
				teacherRoot.CFrame = final
			end
			teacherRoot.Anchored = anchored
		end
		stopAnimation(actor, "Walk")
		if active and activeMap == map then
			ReplicatedStorage:SetAttribute("Cutscene", nil)
			entranceUntil = os.clock() + 0.5
		end
	end
	if door and door.Parent then
		door:PivotTo(open)
	end
	if not active or activeMap ~= map or not connected(actor) then
		return
	end
	startEvents()
	for player in participants do
		if isBot(player) then
			BotService.think(player, player:GetAttribute("Role"), botApi)
		end
	end
end

function GameService.winner()
	if not active then
		return nil
	end
	if not connected(teacher) then
		return "None"
	end
	if cleared or (not stage and score >= mapGoal) then
		return "Students"
	end
	local alive = 0
	for player in participants do
		if eligible(player, "Aluno") then
			alive += 1
		end
	end
	if alive == 0 then
		return "Teacher"
	end
	return nil
end

-- Participantes e papéis da partida atual (chamar antes de stop, que limpa os papéis).
function GameService.roster()
	local list = {}
	for player in participants do
		table.insert(list, { player = player, role = player:GetAttribute("Role"), bot = isBot(player) })
	end
	return list
end

function GameService.stop()
	zones = {}
	-- Desfaz o bônus do ginásio e a lentidão da poça antes de voltar ao lobby.
	for humanoid, speed in speedBase do
		if humanoid.Parent then
			humanoid.WalkSpeed = speed
		end
	end
	speedBase = {}
	ReplicatedStorage:SetAttribute("StageReached", stage)
	eventRun += 1
	clearEvent()
	clearNote()
	stage, stageInfo, boards = nil, {}, {}
	gymCourt, gymSprintRoot = nil, nil
	table.clear(gymContacts)
	table.clear(gymProtectedUntil)
	publishStage()
	for player in hidden do
		unhide(player)
	end
	active = false
	entranceUntil = 0
	ReplicatedStorage:SetAttribute("Cutscene", nil)
	for player, tracks in animations do
		for kind in tracks do
			stopAnimation(player, kind)
		end
	end
	animations = {}
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for player in participants do
		if isBot(player) then
			BotService.remove(player)
		elseif connected(player) then
			local character = player.Character
			local detector = character and character:FindFirstChild("FlagrarAluno")
			if detector then
				detector:Destroy()
			end
			if character then
				Uniform.clear(character)
			end
			local marker = character and character:FindFirstChild("IndicadorBagunca")
			if marker then
				marker:Destroy()
			end
			resetPlayer(player)
			MapService.lobby(player)
		end
	end
	participants = {}
	started = {}
	teacher = nil
	MapService.unload()
end

function GameService.preparePlayer(player)
	resetPlayer(player)
	local function onCharacter(character)
		character:WaitForChild("HumanoidRootPart", 10)
		if not participants[player] then
			MapService.lobby(player)
		end
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

return GameService
