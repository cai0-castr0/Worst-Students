--!nonstrict
-- Regras da rodada são verificadas no servidor, inclusive tarefas e flagrantes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local Config = require(ReplicatedStorage.Shared.Config)
local TaskDefinitions = require(ReplicatedStorage.Shared.TaskDefinitions)
local MapService = require(script.Parent.MapService)

local GameService = {}
local participants = {}
local connections = {}
local active = false
local teacher = nil
local score = 0
local catches = 0
local started = {}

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

local function root(player)
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

local function near(player, part, distance)
	local characterRoot = root(player)
	return characterRoot and (characterRoot.Position - part.Position).Magnitude <= distance
end

local function setScore()
	ReplicatedStorage:SetAttribute("TasksDone", score)
	ReplicatedStorage:SetAttribute("TasksGoal", Config.TASK_GOAL)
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

local function handleCatch(catcher, target)
	if not eligible(catcher, "Professor") or not eligible(target, "Aluno") then
		return
	end
	if catcher:GetAttribute("DeCostas") or not target:GetAttribute("FazendoTarefa") then
		return
	end
	local from, to = root(catcher), root(target)
	if not from or not to then
		return
	end
	local direction = to.Position - from.Position
	if direction.Magnitude < 0.01 or direction.Magnitude > Config.CATCH_DISTANCE then
		return
	end
	if from.CFrame.LookVector:Dot(direction.Unit) < Config.CATCH_VIEW_DOT then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { catcher.Character }
	local hit = workspace:Raycast(from.Position, direction, params)
	if hit and not hit.Instance:IsDescendantOf(target.Character) then
		return
	end
	target:SetAttribute("FazendoTarefa", false)
	started[target] = nil
	local strikes = (target:GetAttribute("Advertencias") or 0) + 1
	target:SetAttribute("Advertencias", strikes)
	catches += 1
	if strikes >= Config.MAX_STRIKES then
		target:SetAttribute("Eliminado", true)
		MapService.office(target)
	end
	setScore()
end

-- API interna do servidor; não aceita pedidos diretos de clientes.
GameService.tryCatch = handleCatch

local function attachCatch(player)
	local character = player.Character
	if not character or not eligible(player, "Aluno") then
		return
	end
	local detector = Instance.new("ClickDetector")
	detector.Name = "FlagrarAluno"
	detector.MaxActivationDistance = Config.CATCH_DISTANCE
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

local function setupTask(part)
	local definition = TaskDefinitions.Bolinha
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = definition.Name
	prompt.ActionText = definition.ActionText
	prompt.ObjectText = definition.ObjectText
	prompt.HoldDuration = definition.Duration
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	connect(prompt.PromptButtonHoldBegan, function(player)
		if not eligible(player, "Aluno") or not near(player, part, 10) or started[player] then
			return
		end
		started[player] = { prompt = prompt, at = os.clock() }
		player:SetAttribute("FazendoTarefa", true)
	end)
	connect(prompt.PromptButtonHoldEnded, function(player)
		local session = started[player]
		if not session or session.prompt ~= prompt then
			return
		end
		-- Triggered pode chegar após HoldEnded; preserva a sessão por um instante.
		task.delay(0.2, function()
			if started[player] == session then
				started[player] = nil
				player:SetAttribute("FazendoTarefa", false)
			end
		end)
	end)
	connect(prompt.Triggered, function(player)
		local session = started[player]
		if
			not eligible(player, "Aluno")
			or not session
			or session.prompt ~= prompt
			or os.clock() - session.at < definition.Duration - 0.2
			or not near(player, part, 10)
		then
			return
		end
		started[player] = nil
		player:SetAttribute("FazendoTarefa", false)
		score += definition.Points
		setScore()
	end)
end

local function setupBoard(map)
	local board = map:FindFirstChild("Lousa", true)
	if not board or not board:IsA("BasePart") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EscreverNoQuadro"
	prompt.ActionText = "Escrever no quadro"
	prompt.ObjectText = "Quadro"
	prompt.HoldDuration = 3
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = board
	connect(prompt.PromptButtonHoldBegan, function(player)
		if not eligible(player, "Professor") or not near(player, board, 12) then
			return
		end
		local characterRoot = root(player)
		if not characterRoot then
			return
		end
		local pos = characterRoot.Position
		characterRoot.CFrame = CFrame.lookAt(pos, Vector3.new(board.Position.X, pos.Y, board.Position.Z))
		player:SetAttribute("DeCostas", true)
	end)
	local function stop(player)
		if connected(player) then
			player:SetAttribute("DeCostas", false)
		end
	end
	connect(prompt.PromptButtonHoldEnded, stop)
	connect(prompt.Triggered, stop)
end

function GameService.start(players)
	participants = {}
	started = {}
	score, catches = 0, 0
	active = true
	local map = MapService.load()
	local chosen = Random.new():NextInteger(1, #players)
	teacher = players[chosen]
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
		connect(player.CharacterAdded, function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			if not active or not participants[player] then
				return
			end
			player:SetAttribute("FazendoTarefa", false)
			player:SetAttribute("DeCostas", false)
			started[player] = nil
			if player:GetAttribute("Eliminado") then
				MapService.office(player)
			else
				MapService.spawn(player, role, player:GetAttribute("RoundSpawnIndex"))
				attachCatch(player)
			end
		end)
	end
	local desks = map:FindFirstChild("Carteiras", true)
	if desks then
		for _, desk in desks:GetChildren() do
			local top = desk:FindFirstChild("Tampo", true)
			if top and top:IsA("BasePart") then
				setupTask(top)
			end
		end
	end
	setupBoard(map)
	setScore()
end

function GameService.winner()
	if not active then
		return nil
	end
	if not connected(teacher) then
		return "None"
	end
	if score >= Config.TASK_GOAL then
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

function GameService.stop()
	active = false
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for player in participants do
		if connected(player) then
			local character = player.Character
			local detector = character and character:FindFirstChild("FlagrarAluno")
			if detector then
				detector:Destroy()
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
