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
	for index = #bots, 1, -1 do
		BotService.remove(bots[index])
	end
end

local function rootOf(bot)
	return bot.Model:FindFirstChild("HumanoidRootPart")
end

-- Caminha até o ponto (com caminho calculado quando possível). Retorna se chegou.
local function moveTo(bot, target, timeout)
	local humanoid = bot.Model:FindFirstChildOfClass("Humanoid")
	local root = rootOf(bot)
	if not humanoid or not root then
		return false
	end
	local points = { target }
	local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = false })
	local ok = pcall(function()
		path:ComputeAsync(root.Position, target)
	end)
	if ok and path.Status == Enum.PathStatus.Success then
		points = {}
		for _, waypoint in path:GetWaypoints() do
			table.insert(points, waypoint.Position)
		end
	end
	local deadline = os.clock() + timeout
	for _, point in points do
		humanoid:MoveTo(point)
		while bot.running and os.clock() < deadline do
			local delta = Vector3.new(point.X - root.Position.X, 0, point.Z - root.Position.Z)
			if delta.Magnitude < 2.5 then
				break
			end
			task.wait(0.1)
		end
		if not bot.running or os.clock() >= deadline then
			break
		end
	end
	local delta = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	return bot.running and delta.Magnitude < 4
end

local function faceTowards(bot, position)
	local root = rootOf(bot)
	if root then
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(position.X, root.Position.Y, position.Z))
	end
end

local function studentBrain(bot, api)
	local random = Random.new()
	task.wait(random:NextNumber(1, 3))
	while bot.running and api.active() do
		if not api.eligible(bot, "Aluno") then
			task.wait(1)
			continue
		end
		local choices = {}
		for _, point in api.taskPoints() do
			if not api.occupied(point) then
				table.insert(choices, point)
			end
		end
		local point = choices[random:NextInteger(1, math.max(#choices, 1))]
		if not point then
			task.wait(1)
			continue
		end
		local part = point.part
		local target = Vector3.new(part.Position.X + part.Size.X / 2 + 2.5, 3, part.Position.Z)
		moveTo(bot, target, 14)
		-- Espera o professor parar de olhar, com um limite de paciência.
		local waited = 0
		while bot.running and api.active() and api.isWatching(bot) and waited < Config.BOT_PATIENCE do
			waited += 0.25
			task.wait(0.25)
		end
		if not (bot.running and api.active() and api.eligible(bot, "Aluno")) then
			continue
		end
		faceTowards(bot, part.Position)
		point.begin(bot)
		local startedAt = os.clock()
		local reaction = random:NextNumber(Config.BOT_REACTION_MIN, Config.BOT_REACTION_MAX)
		local watchedSince = nil
		while
			bot.running
			and api.active()
			and bot:GetAttribute("FazendoTarefa")
			and os.clock() - startedAt < point.definition.Duration + 0.1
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
		if bot:GetAttribute("FazendoTarefa") and os.clock() - startedAt >= point.definition.Duration then
			point.finish(bot)
		end
		task.wait(random:NextNumber(1, 3))
	end
end

local function teacherBrain(bot, api)
	local random = Random.new()
	local lastCatch = 0
	task.spawn(function()
		local seen = {}
		while bot.running and api.active() do
			task.wait(0.2)
			local doing, visible = 0, 0
			for _, student in api.students() do
				if student:GetAttribute("FazendoTarefa") then
					doing += 1
					if api.canSee(bot, student) then
						visible += 1
					end
				end
			end
			if doing > 0 and random:NextNumber() < 0.1 then
				if bot:GetAttribute("DeCostas") then
					api.useAbility(bot, "VirarRapido")
				elseif visible == 0 then
					api.useAbility(bot, "ChamarAtencao")
				end
			end
			if bot:GetAttribute("DeCostas") then
				table.clear(seen)
				continue
			end
			for _, student in api.students() do
				if student:GetAttribute("FazendoTarefa") and api.canSee(bot, student) then
					seen[student] = seen[student] or os.clock()
					if
						os.clock() - seen[student] >= Config.BOT_CATCH_DELAY
						and os.clock() - lastCatch >= 1.5
					then
						api.tryCatch(bot, student)
						lastCatch = os.clock()
						seen[student] = nil
					end
				else
					seen[student] = nil
				end
			end
		end
	end)
	task.wait(random:NextNumber(2, 4))
	while bot.running and api.active() do
		local board = api.board()
		if board and random:NextNumber() < 0.3 then
			local part = board.part
			local target = Vector3.new(part.Position.X + random:NextNumber(-5, 5), 3, part.Position.Z + 3.5)
			if moveTo(bot, target, 14) then
				faceTowards(bot, part.Position)
				board.begin(bot)
				task.wait(3.3)
				board.stop(bot)
			end
		else
			local points = api.patrolPoints()
			local target = points[random:NextInteger(1, math.max(#points, 1))]
			if target then
				moveTo(bot, target, 14)
				local students = api.students()
				local watched = students[random:NextInteger(1, math.max(#students, 1))]
				local root = watched and watched.Character and watched.Character:FindFirstChild("HumanoidRootPart")
				if root then
					faceTowards(bot, root.Position)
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
