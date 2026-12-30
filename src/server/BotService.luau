--!nonstrict
-- Bots: corpos (rigs) e comportamento de aluno e de professor.
-- Um bot imita o que o GameService usa de um Player (atributos, Character, UserId, Parent),
-- então passa pelas mesmas regras e validações do servidor.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local BotService = {}
local TAG = "BotParticipante"
local bots = {}
local level = Config.BOT_LEVELS[Config.BOT_DIFFICULTY]
local claims = {} -- [peça da tarefa] = aluno-bot indo para ela (dividem as tarefas)

function BotService.setLevel(name)
	level = Config.BOT_LEVELS[name] or Config.BOT_LEVELS[Config.BOT_DIFFICULTY]
end
local counter = 0
local folder

local Bot = {}
Bot.__index = Bot

function Bot:GetAttribute(name)
	return self.Model:GetAttribute(name)
end

function Bot:SetAttribute(name, value)
	self.Model:SetAttribute(name, value)
end

function Bot:GetAttributeChangedSignal(name)
	return self.Model:GetAttributeChangedSignal(name)
end

local NAMES = { "Ana", "Bruno", "Carla", "Diego", "Elisa", "Fabio", "Gabi", "Hugo", "Iara", "Joao", "Lia", "Mateus" }
local SKINS = {
	Color3.fromRGB(255, 204, 153),
	Color3.fromRGB(234, 184, 146),
	Color3.fromRGB(190, 134, 98),
	Color3.fromRGB(124, 92, 70),
}
local SHIRTS = {
	Color3.fromRGB(92, 153, 178),
	Color3.fromRGB(120, 190, 110),
	Color3.fromRGB(214, 130, 90),
	Color3.fromRGB(180, 110, 200),
	Color3.fromRGB(230, 200, 80),
}
local WALK = "rbxassetid://507777826"
local IDLE = "rbxassetid://507766666"

local function setupMovementAnimations(model, humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local function load(id, priority, looped)
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local ok, track = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		if not ok then
			return nil
		end
		track.Priority = priority
		track.Looped = looped
		return track
	end
	local walk = load(WALK, Enum.AnimationPriority.Movement, true)
	local idle = load(IDLE, Enum.AnimationPriority.Idle, true)
	if idle then
		idle:Play()
	end
	if walk then
		humanoid.Running:Connect(function(speed)
			if speed > 0.5 then
				if not walk.IsPlaying then
					walk:Play(0.2)
				end
				walk:AdjustSpeed(math.clamp(speed / 14, 0.5, 1.5))
			else
				walk:Stop(0.2)
			end
		end)
	end
end

local function build(label, tag, startPosition)
	local random = Random.new()
	local description = Instance.new("HumanoidDescription")
	local skin = SKINS[random:NextInteger(1, #SKINS)]
	local shirt = SHIRTS[random:NextInteger(1, #SHIRTS)]
	description.HeadColor, description.TorsoColor = skin, shirt
	description.LeftArmColor, description.RightArmColor = skin, skin
	description.LeftLegColor, description.RightLegColor = Color3.fromRGB(60, 70, 90), Color3.fromRGB(60, 70, 90)
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	description:Destroy()
	if not ok or not model then
		warn(`[Bots] Não foi possível criar o corpo do bot: {model}`)
		return nil
	end
	counter += 1
	local name = NAMES[(counter - 1) % #NAMES + 1]
	model.Name = `Bot{counter}`
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = `{label} {name}`
	humanoid.WalkSpeed = Config.BOT_WALK_SPEED
	if not folder or not folder.Parent then
		folder = Instance.new("Folder")
		folder.Name = "Bots"
		folder.Parent = Workspace
	end
	model:PivotTo(CFrame.new(startPosition))
	model.Parent = folder
	CollectionService:AddTag(model, tag)
	pcall(function()
		model.HumanoidRootPart:SetNetworkOwner(nil)
	end)
	setupMovementAnimations(model, humanoid)
	local bot = setmetatable({
		Model = model,
		Character = model,
		Name = model.Name,
		DisplayName = humanoid.DisplayName,
		UserId = -counter,
		IsBot = true,
		Parent = Players,
		Team = nil,
		Neutral = true,
		running = true,
		CharacterAdded = Instance.new("BindableEvent").Event,
	}, Bot)
	return bot
end

function BotService.create()
	local bot = build("[BOT]", TAG, Vector3.new(Random.new():NextNumber(-10, 10), 6, 120))
	if bot then
		table.insert(bots, bot)
	end
	return bot
end

function BotService.fromModel(model)
	for _, bot in bots do
		if bot.Model == model then
			return bot
		end
	end
	return nil
end

function BotService.remove(bot)
	bot.running = false
	bot.Parent = nil
	if bot.Model then
		bot.Model:Destroy()
	end
	local index = table.find(bots, bot)
	if index then
		table.remove(bots, index)
	end
end

function BotService.clear()
	table.clear(claims)
	for index = #bots, 1, -1 do
		BotService.remove(bots[index])
	end
end

local function rootOf(bot)
	return bot.Model:FindFirstChild("HumanoidRootPart")
end

local function flat(vector)
	return Vector3.new(vector.X, 0, vector.Z)
end

-- Navegação (padrão da documentação de Pathfinding): caminho calculado com ComputeAsync, avanço
-- ponto a ponto, recálculo quando o caminho é bloqueado e detecção de travamento (pula e recalcula).
-- target pode ser um Vector3 ou uma função que devolve o destino atual (para perseguir alguém).
-- Retorna se chegou a menos de `arrive` studs.
local function moveTo(bot, target, timeout, arrive)
	-- Sempre cede um quadro: os laços dos bots chamam isto e um retorno imediato travava o script.
	task.wait()
	local humanoid = bot.Model:FindFirstChildOfClass("Humanoid")
	local root = rootOf(bot)
	if not humanoid or not root then
		return false
	end
	arrive = arrive or 3.5
	local function goal()
		return if type(target) == "function" then target() else target
	end
	local path = PathfindingService:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = true,
		WaypointSpacing = 6,
	})
	local waypoints, index = nil, 1
	local blocked = false
	local blockedConnection = path.Blocked:Connect(function(blockedIndex)
		if waypoints and blockedIndex >= index then
			blocked = true
		end
	end)
	local function compute(destination)
		local ok = pcall(function()
			path:ComputeAsync(root.Position, destination)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			waypoints, index, blocked = path:GetWaypoints(), 2, false
			return true
		end
		waypoints, index = nil, 1
		return false
	end
	local deadline = os.clock() + timeout
	local destination = goal()
	local plannedFor = destination
	local lastCheck, lastPosition = os.clock(), root.Position
	local stuck = 0
	local lastPlan = 0
	local reached = false
	while bot.running and os.clock() < deadline and humanoid.Health > 0 do
		destination = goal()
		if not destination then
			break
		end
		if (flat(destination - root.Position)).Magnitude <= arrive then
			reached = true
			break
		end
		-- Recalcula: primeira vez, caminho bloqueado, destino móvel ou sem caminho.
		local moved = (flat(destination - plannedFor)).Magnitude > 5
		if (not waypoints or blocked or moved or index > #waypoints) and os.clock() - lastPlan > 0.4 then
			lastPlan = os.clock()
			plannedFor = destination
			if not compute(destination) then
				-- Sem caminho: anda reto e deixa a detecção de travamento agir.
				humanoid:MoveTo(destination)
			end
		end
		if waypoints and waypoints[index] then
			local waypoint = waypoints[index]
			humanoid:MoveTo(waypoint.Position)
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				humanoid.Jump = true
			end
			-- Chegou (ou passou) do ponto: avança, pulando pontos já ultrapassados.
			local toPoint = flat(waypoint.Position - root.Position)
			if toPoint.Magnitude < 2.5 then
				index += 1
			elseif waypoints[index + 1] then
				local nextDelta = flat(waypoints[index + 1].Position - root.Position)
				if nextDelta.Magnitude < toPoint.Magnitude and toPoint.Magnitude < 5 then
					index += 1
				end
			end
		end
		-- Travamento: quase não saiu do lugar em ~0,9 s.
		if os.clock() - lastCheck >= 0.9 then
			if (root.Position - lastPosition).Magnitude < 0.8 then
				stuck += 1
				humanoid.Jump = true
				blocked = true
				if stuck >= 5 then
					break
				end
			else
				stuck = 0
			end
			lastCheck, lastPosition = os.clock(), root.Position
		end
		task.wait(0.1)
	end
	blockedConnection:Disconnect()
	if humanoid.Parent then
		humanoid:MoveTo(root.Position)
	end
	return reached or (bot.running and destination ~= nil and (flat(destination - root.Position)).Magnitude <= arrive + 1)
end

local function faceTowards(bot, position)
	local root = rootOf(bot)
	if root then
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(position.X, root.Position.Y, position.Z))
	end
end

local function positionOf(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root and root.Position or nil
end

-- Esconderijo livre mais próximo que não fique ainda mais perto do professor.
local function findHideSpot(root, api, reach)
	local teacher = api.teacherPosition()
	local best, bestDistance = nil, reach
	for _, part in api.hideSpots() do
		local distance = flat(part.Position - root.Position).Magnitude
		if
			distance < bestDistance
			and not api.spotTaken(part)
			and (not teacher or (part.Position - teacher).Magnitude > 6)
		then
			best, bestDistance = part, distance
		end
	end
	return best
end

-- Vai até o esconderijo e espera o professor se afastar.
local function tryHide(bot, api, random)
	local root = rootOf(bot)
	local spot = root and findHideSpot(root, api, 24)
	if not spot then
		return false
	end
	if not moveTo(bot, spot.Position, 4, math.max(spot.Size.X, spot.Size.Z) / 2 + 3) or not api.hide(bot, spot) then
		return false
	end
	local leaveAt = os.clock() + random:NextNumber(3, Config.HIDE_MAX - 0.5)
	while bot.running and api.active() and bot:GetAttribute("Escondido") and os.clock() < leaveAt do
		task.wait(0.4)
		local position, teacher = positionOf(bot), api.teacherPosition()
		if position and teacher and (position - teacher).Magnitude > 24 then
			break
		end
	end
	api.unhide(bot)
	return true
end

-- Aluno-bot: escolhe a tarefa pelo custo-benefício (perto, longe do professor, professor de costas),
-- foge quando o professor se aproxima olhando para ele e vai à diretoria... só se for pego.
local function studentBrain(bot, api)
	local random = Random.new()
	-- Cada bot tem o seu jeito: uns são afoitos, outros esperam mais.
	local boldness = random:NextNumber(0.6, 1.4)
	task.wait(random:NextNumber(1, 3))
	local function teacherThreat()
		local position, look = api.teacherPosition(), api.teacherLook()
		local root = rootOf(bot)
		if not position or not look or not root then
			return nil
		end
		local delta = root.Position - position
		return delta.Magnitude, look:Dot(delta.Unit)
	end
	while bot.running and api.active() do
		if not api.eligible(bot, "Aluno") then
			task.wait(1)
			continue
		end
		local root = rootOf(bot)
		-- Professor muito perto e olhando: disfarça afastando-se antes de tentar qualquer coisa.
		local distance, facing = teacherThreat()
		if root and distance and distance < 12 and (api.contactClass() or facing > 0.3) then
			local away = flat(root.Position - api.teacherPosition())
			local hid = random:NextNumber() < level.hide and tryHide(bot, api, random)
			if not hid and away.Magnitude > 0.1 then
				if distance < 8 then
					api.useAbility(bot, "Corrida")
				end
				moveTo(bot, root.Position + away.Unit * 14, 4, 4)
			end
		end
		-- Pontua cada tarefa livre; sorteio ponderado para os bots não andarem em fila.
		local options, total = {}, 0
		for _, point in api.taskPoints() do
			local claimer = claims[point.part]
			if not api.occupied(point) and root and (not claimer or claimer == bot or not claimer.running) then
				local score = 40 - (point.part.Position - root.Position).Magnitude * 0.6 + point.definition.Points * 2
				local teacherPosition = api.teacherPosition()
				if teacherPosition then
					local gap = (point.part.Position - teacherPosition).Magnitude
					score += math.clamp(gap - 20, -25, 25) * 0.7
				end
				score = math.max(score, 1)
				total += score
				table.insert(options, { point = point, score = score })
			end
		end
		local point = nil
		local roll = random:NextNumber() * total
		for _, option in options do
			roll -= option.score
			if roll <= 0 then
				point = option.point
				break
			end
		end
		if not point then
			task.wait(1)
			continue
		end
		local part = point.part
		local side = if root and root.Position.X < part.Position.X then -1 else 1
		local target = Vector3.new(part.Position.X + side * (part.Size.X / 2 + 2.5), 3, part.Position.Z)
		for claimed, claimer in claims do
			if claimer == bot then
				claims[claimed] = nil
			end
		end
		claims[part] = bot
		moveTo(bot, target, 18)
		-- Espera o professor parar de olhar, com um limite de paciência.
		local waited = 0
		while bot.running and api.active() and api.isWatching(bot) and waited < Config.BOT_PATIENCE * boldness do
			waited += 0.25
			task.wait(0.25)
		end
		if not (bot.running and api.active() and api.eligible(bot, "Aluno")) then
			continue
		end
		local rootNow = rootOf(bot)
		if not rootNow or (flat(part.Position - rootNow.Position)).Magnitude > 9 then
			task.wait(0.2)
			continue -- não chegou perto o bastante (caminho bloqueado ou troca de aula)
		end
		faceTowards(bot, part.Position)
		point.begin(bot)
		local startedAt = os.clock()
		local reaction = random:NextNumber(Config.BOT_REACTION_MIN, Config.BOT_REACTION_MAX) * level.reaction
		if random:NextNumber() < level.mistake then
			reaction *= 3 -- vacilou: demorou a perceber
		end
		local watchedSince = nil
		while
			bot.running
			and api.active()
			and bot:GetAttribute("FazendoTarefa")
			and os.clock() - startedAt < point.botDuration + 0.1
		do
			task.wait(0.15)
			if api.isWatching(bot) then
				if not watchedSince then
					api.useAbility(bot, "Distracao")
				end
				watchedSince = watchedSince or os.clock()
				if os.clock() - watchedSince >= reaction then
					point.cancel(bot)
					break
				end
			else
				watchedSince = nil
			end
		end
		if bot:GetAttribute("FazendoTarefa") and os.clock() - startedAt >= point.botDuration then
			point.finish(bot)
		end
		-- Na pausa, às vezes fica parado de vigia para os colegas quando o professor está por perto.
		local teacherDistance = teacherThreat()
		if teacherDistance and teacherDistance < 35 and random:NextNumber() < 0.35 then
			api.useAbility(bot, "Vigiar")
		end
		task.wait(random:NextNumber(3, 6))
	end
end

-- Professor-bot: patrulha cobrindo a sala (prefere pontos há mais tempo sem visita), investiga barulhos,
-- persegue quem viu fazendo bagunça e usa as habilidades de forma reativa.
local function teacherBrain(bot, api)
	local random = Random.new()
	local lastCatch = 0
	local visited = {}
	local handledNoise = 0
	local chasing = nil -- aluno visto fazendo bagunça (posição atualizada)
	local lastSeen = nil -- { position, at }: onde viu alguém pela última vez
	task.spawn(function()
		local seen = {}
		while bot.running and api.active() do
			task.wait(0.2)
			local doing, visible = 0, 0
			chasing = nil
			local heard, heardDistance = nil, 24
			local myRoot = rootOf(bot)
			local contactClass = api.contactClass()
			for _, student in api.students() do
				if contactClass or student:GetAttribute("FazendoTarefa") or student:GetAttribute("Bilhete") then
					doing += 1
					if api.canSee(bot, student) then
						visible += 1
						chasing = chasing or student
						local position = positionOf(student)
						lastSeen = position and { position = position, at = os.clock() } or lastSeen
					else
						-- Ouve movimento por perto e se vira para olhar (não enxerga através de paredes).
						local position = positionOf(student)
						if myRoot and position and (position - myRoot.Position).Magnitude < heardDistance then
							heard, heardDistance = position, (position - myRoot.Position).Magnitude
						end
					end
				end
			end
			if contactClass and chasing then
				api.useAbility(bot, "CorridaGinasio")
			end
			if heard and visible == 0 and not bot:GetAttribute("DeCostas") and random:NextNumber() < 0.25 then
				faceTowards(bot, heard)
			end
			if doing > 0 and random:NextNumber() < 0.1 then
				if bot:GetAttribute("DeCostas") then
					api.useAbility(bot, "VirarRapido")
				elseif visible == 0 then
					api.useAbility(bot, "ChamarAtencao")
				end
			end
			if not contactClass and myRoot and not bot:GetAttribute("DeCostas") then
				for _, student in api.students() do
					local position = positionOf(student)
					if
						position
						and (position - myRoot.Position).Magnitude < 6
						and random:NextNumber() < (if student:GetAttribute("Suspeito") then 0.3 else 0.02)
					then
						api.useAbility(bot, "Inspecionar")
						break
					end
				end
			end
			if contactClass or bot:GetAttribute("DeCostas") then
				table.clear(seen)
				continue
			end
			for _, student in api.students() do
				if (student:GetAttribute("FazendoTarefa") or student:GetAttribute("Bilhete")) and api.canSee(bot, student) then
					seen[student] = seen[student] or os.clock()
					if
						os.clock() - seen[student] >= Config.BOT_CATCH_DELAY * level.catchDelay
						and os.clock() - lastCatch >= 1.5
					then
						if random:NextNumber() >= level.mistake then
							api.tryCatch(bot, student)
						end
						lastCatch = os.clock()
						seen[student] = nil
					end
				else
					seen[student] = nil
				end
			end
		end
	end)
	-- Perdeu de vista: vai ao último lugar, olha em volta e confere os esconderijos por perto.
	local function search()
		local trail = lastSeen
		lastSeen = nil
		moveTo(bot, Vector3.new(trail.position.X, 3, trail.position.Z), 8, 4)
		for _ = 1, 3 do
			local root = rootOf(bot)
			if chasing or not root or bot:GetAttribute("DeCostas") then
				return
			end
			root.CFrame *= CFrame.Angles(0, math.rad(120), 0)
			task.wait(0.45)
		end
		for _, part in api.hideSpots() do
			if not (bot.running and api.active()) or chasing then
				return
			end
			if (part.Position - trail.position).Magnitude < 16 and random:NextNumber() >= level.mistake then
				local reach = math.max(part.Size.X, part.Size.Z) / 2 + 4
				if moveTo(bot, Vector3.new(part.Position.X, 3, part.Position.Z), 5, reach) then
					faceTowards(bot, part.Position)
					task.wait(0.8)
					api.searchSpot(bot, part)
				end
				return
			end
		end
	end

	task.wait(random:NextNumber(2, 4))
	while bot.running and api.active() do
		local root = rootOf(bot)
		local noise = api.lastNoise()
		local board = api.board()
		if bot:GetAttribute("DeCostas") then
			task.wait(0.3)
		elseif lastSeen and not chasing and os.clock() - lastSeen.at < level.memory and not api.contactClass() then
			search()
		elseif noise and noise.at > handledNoise and os.clock() - noise.at < 7 and root then
			-- Ouviu barulho: vai até lá e olha em volta.
			handledNoise = noise.at
			moveTo(bot, noise.position + Vector3.new(0, 3 - noise.position.Y, 0), 10, 8)
			task.wait(random:NextNumber(0.6, 1.2))
		elseif board and random:NextNumber() < 0.25 then
			local part = board.part
			local target = Vector3.new(part.Position.X + random:NextNumber(-5, 5), 3, part.Position.Z + 3.5)
			if moveTo(bot, target, 16) then
				faceTowards(bot, part.Position)
				board.begin(bot)
				task.wait(3.3)
				board.stop(bot)
			end
		else
			local points = api.patrolPoints()
			-- Prefere o ponto menos visitado (com sorteio para não ficar previsível).
			local best, bestScore = nil, -math.huge
			for _, point in points do
				local key = string.format("%d,%d", point.X, point.Z)
				local score = (os.clock() - (visited[key] or 0)) + random:NextNumber(0, 25)
				if root then
					score -= (point - root.Position).Magnitude * 0.15
				end
				if score > bestScore then
					best, bestScore = point, score
				end
			end
			if best then
				visited[string.format("%d,%d", best.X, best.Z)] = os.clock()
				-- Caminha, mas desvia para perseguir quem for visto fazendo bagunça.
				moveTo(bot, function()
					local student = chasing
					local position = student and positionOf(student)
					return position or best
				end, 14, if api.contactClass() then 2.5 else 5)
				local students = api.students()
				local watched = students[random:NextInteger(1, math.max(#students, 1))]
				local studentPosition = watched and positionOf(watched)
				if studentPosition then
					faceTowards(bot, studentPosition)
				end
				task.wait(random:NextNumber(1, 2.2))
			else
				task.wait(1)
			end
		end
	end
end

function BotService.think(bot, role, api)
	task.spawn(function()
		local ok, err = pcall(if role == "Professor" then teacherBrain else studentBrain, bot, api)
		if not ok then
			warn(`[Bots] {bot.Name}: {err}`)
		end
	end)
end

-- Alunos do ambiente: só dão vida ao lobby. Não têm papel nem entram nas partidas.
local TIPS = {
	"Pise em um quadrado colorido para entrar numa sala!",
	"O professor é sorteado entre os jogadores da sala.",
	"Dica: o professor não vê quem está atrás dele.",
	"Treino é a sala para jogar sozinho com bots.",
}
local CHATTER = {
	"Será que hoje tem prova?",
	"Eu não fiz o dever...",
	"Vem, vamos jogar bolinha de papel!",
	"O professor está de olho!",
	"Já tocou o sinal?",
}

local function bubble(bot, text)
	local head = bot.Model:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("Balao")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Balao"
	gui.Size = UDim2.fromOffset(190, 44)
	gui.StudsOffset = Vector3.new(0, 3, 0)
	gui.MaxDistance = 60
	gui.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.TextColor3 = Color3.fromRGB(28, 39, 52)
	label.Font = Enum.Font.GothamMedium
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	local round = Instance.new("UICorner")
	round.Parent = label
	task.delay(4, function()
		gui:Destroy()
	end)
end

local ambient = {}

function BotService.startAmbient(count)
	local random = Random.new()
	for index = 1, count do
		task.spawn(function()
			local bot = build("[NPC]", "AlunoAmbiente", Vector3.new(random:NextNumber(-30, 30), 5, random:NextNumber(58, 76)))
			if not bot then
				return
			end
			table.insert(ambient, bot)
			local lastTip = 0
			task.spawn(function()
				while bot.running do
					task.wait(0.5)
					local root = rootOf(bot)
					for _, player in Players:GetPlayers() do
						local other = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
						if root and other and (other.Position - root.Position).Magnitude < 9 and os.clock() - lastTip > 20 then
							lastTip = os.clock()
							faceTowards(bot, other.Position)
							bubble(bot, TIPS[random:NextInteger(1, #TIPS)])
						end
					end
				end
			end)
			task.wait(random:NextNumber(0, 3))
			while bot.running do
				moveTo(bot, Vector3.new(random:NextNumber(-34, 34), 3, random:NextNumber(56, 78)), 12)
				if random:NextNumber() < 0.4 then
					bubble(bot, CHATTER[random:NextInteger(1, #CHATTER)])
				end
				task.wait(random:NextNumber(2, 6))
			end
		end)
	end
end

-- Alunos do ambiente na escola: passeiam pelos pontos da pasta Ambiente do mapa, conversam e
-- reagem ao professor. Não têm papel, não contam como alunos e não bloqueiam a visão do flagra.
local SCHOOL_CHATTER = {
	"Você viu a prova de ontem?",
	"Tô com fome...",
	"Já fez o dever de casa?",
	"Hoje o professor tá de mau humor.",
	"Vamos pro pátio depois?",
	"Shhh, fala baixo!",
}
local SCHOOL_ALERT = {
	"O professor!",
	"Psiu, ele vem aí!",
	"Disfarça, disfarça!",
	"Bom dia, professor!",
}

local school = {}

function BotService.stopSchool()
	for index = #school, 1, -1 do
		local bot = school[index]
		bot.running = false
		bot.Parent = nil
		if bot.Model then
			bot.Model:Destroy()
		end
		school[index] = nil
	end
end

-- map: modelo do mapa ativo; teacherRoot: função que devolve a posição do professor (ou nil).
function BotService.startSchool(map, teacherPosition)
	BotService.stopSchool()
	local folder = map and map:FindFirstChild("Ambiente")
	local count = math.min(map and map:GetAttribute("AlunosAmbiente") or 0, Config.SCHOOL_NPCS_MAX)
	if not folder or count <= 0 then
		return
	end
	local points = {}
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(points, part.Position)
		end
	end
	if #points == 0 then
		return
	end
	local random = Random.new()
	for _ = 1, count do
		task.spawn(function()
			local start = points[random:NextInteger(1, #points)] + Vector3.new(random:NextNumber(-2, 2), 3, random:NextNumber(-2, 2))
			local bot = build("[NPC]", "AlunoAmbiente", start)
			if not bot then
				return
			end
			if not map.Parent then
				bot.running = false
				bot.Model:Destroy()
				return
			end
			table.insert(school, bot)
			local lastAlert = 0
			task.spawn(function()
				while bot.running do
					task.wait(0.5)
					local root = rootOf(bot)
					local position = teacherPosition()
					if root and position and (position - root.Position).Magnitude < 12 and os.clock() - lastAlert > 15 then
						lastAlert = os.clock()
						faceTowards(bot, position)
						bubble(bot, SCHOOL_ALERT[random:NextInteger(1, #SCHOOL_ALERT)])
					end
				end
			end)
			task.wait(random:NextNumber(0, 3))
			while bot.running do
				local target = points[random:NextInteger(1, #points)]
				moveTo(bot, target + Vector3.new(random:NextNumber(-3, 3), 0, random:NextNumber(-3, 3)), 20)
				if bot.running and random:NextNumber() < 0.5 then
					bubble(bot, SCHOOL_CHATTER[random:NextInteger(1, #SCHOOL_CHATTER)])
				end
				task.wait(random:NextNumber(2, 7))
			end
		end)
	end
end

BotService.TAG = TAG

return BotService
