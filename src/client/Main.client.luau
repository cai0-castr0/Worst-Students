--!nonstrict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local RoundState = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoundState"))
local Config = require(ReplicatedStorage.Shared.Config)
local AbilityDefinitions = require(ReplicatedStorage.Shared.AbilityDefinitions)
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))
local TeacherPresence = require(script.Parent:WaitForChild("TeacherPresence"))
local UITheme = require(script.Parent:WaitForChild("UITheme"))
local Minigame = require(script.Parent:WaitForChild("Minigame"))
require(script.Parent:WaitForChild("ProceduralAnimator")).start()
local Effects = require(script.Parent:WaitForChild("Effects"))
local Results = require(script.Parent:WaitForChild("Results"))
local Music = require(script.Parent:WaitForChild("Music"))
Music.start()
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "WorstStudentsHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = UITheme.card(gui, "Painel", UDim2.new(1, -116, 0, 130))
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.02)
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(560, 130)
constraint.Parent = panel

local roleLine = Instance.new("Frame")
roleLine.Name = "CorDoPapel"
roleLine.Position = UDim2.fromOffset(16, 13)
roleLine.Size = UDim2.fromOffset(4, 49)
roleLine.BackgroundColor3 = UITheme.Colors.Accent
roleLine.BorderSizePixel = 0
UITheme.corner(roleLine, 2)
roleLine.Parent = panel

local function label(name, y, height, maxSize, font, color)
	local text = UITheme.text(panel, name, "", maxSize, font, color)
	text.Position = UDim2.fromOffset(28, y)
	text.Size = UDim2.new(1, -44, 0, height)
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.Parent = text
	return text
end
local title = label("Estado", 9, 33, 25, UITheme.Fonts.Title, UITheme.Colors.Chalk)
local detail = label("Papel", 43, 22, 15, UITheme.Fonts.Strong, UITheme.Colors.Accent)
local instructions = label("Instrucoes", 72, 35, 14, UITheme.Fonts.Body, UITheme.Colors.Muted)
local clock = UITheme.text(panel, "Relogio", "", 24, UITheme.Fonts.Title, UITheme.Colors.Accent)
clock.AnchorPoint = Vector2.new(1, 0)
clock.Position = UDim2.new(1, -16, 0, 14)
clock.Size = UDim2.fromOffset(76, 42)
clock.BackgroundColor3 = UITheme.Colors.Board
clock.BackgroundTransparency = 0
UITheme.corner(clock, 10)
UITheme.stroke(clock, UITheme.Colors.Accent, 1, 0.55)

local function button(name, text, anchor, position, size)
	local result = UITheme.button(gui, name, text, Color3.fromRGB(42, 94, 112))
	result.AnchorPoint = anchor
	result.Position = position
	result.Size = size
	return result
end

-- Configurações num ícone discreto no canto; o menu abre logo abaixo dele.
local settingsButton = button("Configuracoes", "⚙", Vector2.new(1, 0), UDim2.new(1, -10, 0, 8), UDim2.fromOffset(40, 40))
local function menuButton(name, text, row)
	return button(name, text, Vector2.new(1, 0), UDim2.new(1, -10, 0, 54 + row * 42), UDim2.fromOffset(176, 36))
end
local volumeButton = menuButton("Volume", "Volume: 100%", 0)
local musicButton = menuButton("Musica", "Música: 100%", 3)
musicButton.Visible = false
local tipsButton = menuButton("Dicas", "Dicas: ligadas", 1)
local motionButton = menuButton("Movimento", "Câmera: tremer", 2)
volumeButton.Visible, tipsButton.Visible, motionButton.Visible = false, false, false
local reducedMotion = false
local settingsOpen, showTips, volume = false, true, 1
settingsButton.Activated:Connect(function()
	settingsOpen = not settingsOpen
	volumeButton.Visible, tipsButton.Visible, motionButton.Visible = settingsOpen, settingsOpen, settingsOpen
	musicButton.Visible = settingsOpen
end)
local musicVolume = 1
musicButton.Activated:Connect(function()
	musicVolume = if musicVolume == 1 then 0.5 elseif musicVolume == 0.5 then 0 else 1
	musicButton.Text = `Música: {math.floor(musicVolume * 100)}%`
	Music.setVolume(musicVolume)
end)
motionButton.Activated:Connect(function()
	reducedMotion = not reducedMotion
	motionButton.Text = if reducedMotion then "Câmera: parada" else "Câmera: tremer"
	Effects.setReducedMotion(reducedMotion)
end)
volumeButton.Activated:Connect(function()
	volume = if volume == 1 then 0.5 elseif volume == 0.5 then 0 else 1
	volumeButton.Text = `Volume: {math.floor(volume * 100)}%`
	SoundPlayer.setVolume(volume)
end)
tipsButton.Activated:Connect(function()
	showTips = not showTips
	tipsButton.Text = if showTips then "Dicas: ligadas" else "Dicas: desligadas"
	instructions.Visible = showTips
end)

local alert = Instance.new("TextLabel")
alert.Name = "AlertaProfessor"
alert.AnchorPoint = Vector2.new(0.5, 0)
alert.Position = UDim2.new(0.5, 0, 0.02, 137)
alert.Size = UDim2.fromOffset(250, 34)
alert.BackgroundColor3 = UITheme.Colors.Bad
alert.TextColor3 = Color3.new(1, 1, 1)
alert.Text = "👀 PROFESSOR OLHANDO!"
alert.Font = UITheme.Fonts.Title
alert.TextScaled = true
alert.Visible = false
UITheme.corner(alert, 10)
UITheme.stroke(alert, Color3.new(1, 1, 1), 2, 0.5)
alert.Parent = gui

-- Jogadores e bots (modelos com a tag BotParticipante) têm os mesmos atributos de papel.
local function actors()
	local list = {}
	for _, other in Players:GetPlayers() do
		table.insert(list, { holder = other, character = other.Character, target = other })
	end
	for _, model in CollectionService:GetTagged("BotParticipante") do
		table.insert(list, { holder = model, character = model, target = model })
	end
	return list
end

local function professor()
	for _, actor in actors() do
		if actor.character and actor.holder:GetAttribute("Role") == "Professor" then
			return actor
		end
	end
	return nil
end

-- Barra de progresso das tarefas da turma.
local progress = Instance.new("Frame")
progress.Name = "Progresso"
progress.AnchorPoint = Vector2.new(0.5, 1)
progress.Position = UDim2.new(0.5, 0, 1, -10)
progress.Size = UDim2.new(1, -32, 0, 7)
progress.BackgroundColor3 = Color3.fromRGB(13, 26, 27)
progress.BorderSizePixel = 0
progress.Visible = false
UITheme.corner(progress, 3)
progress.Parent = panel
local progressFill = Instance.new("Frame")
progressFill.Name = "Preenchimento"
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BackgroundColor3 = UITheme.Colors.Accent
progressFill.BorderSizePixel = 0
UITheme.corner(progressFill, 3)
progressFill.Parent = progress
local progressRatio = 0
local progressTween = nil

local function updateProgress(ratio)
	if ratio == progressRatio then
		return
	end
	if progressTween then
		progressTween:Cancel()
		progressTween = nil
	end
	local size = UDim2.fromScale(ratio, 1)
	if ratio > progressRatio then
		progressTween = UITheme.tween(progressFill, 0.24, { Size = size })
	else
		progressFill.Size = size
	end
	progressRatio = ratio
end

-- Fundo com gradiente atrás do texto (o gradiente direto no rótulo escurece as letras).
local function backdrop(label, radius, thickness, transparency)
	label.BackgroundTransparency = 1
	local back = Instance.new("Frame")
	back.Name = "Fundo"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.new(1, 1, 1)
	back.BorderSizePixel = 0
	back.ZIndex = 0
	UITheme.gradient(back, UITheme.Colors.BoardLight, UITheme.Colors.Board)
	UITheme.corner(back, radius)
	UITheme.stroke(back, UITheme.Colors.Chalk, thickness, transparency)
	back.Parent = label
end

-- Cena de entrada do professor: câmera lateral enquanto ele caminha até o quadro.
local banner = Instance.new("TextLabel")
banner.Name = "Cena"
banner.AnchorPoint = Vector2.new(0.5, 1)
banner.Position = UDim2.new(0.5, 0, 1, -72)
banner.Size = UDim2.fromOffset(380, 56)
banner.BackgroundColor3 = Color3.new(1, 1, 1)
banner.BackgroundTransparency = 0.05
banner.TextColor3 = UITheme.Colors.Accent
banner.Font = UITheme.Fonts.Title
banner.TextScaled = true
banner.Text = "O professor chegou!"
banner.Visible = false
backdrop(banner, 14, 2, 0.6)
local bannerFit = Instance.new("UISizeConstraint")
bannerFit.MaxSize = Vector2.new(380, 56)
bannerFit.Parent = banner
banner.Size = UDim2.new(0.9, 0, 0, 56)
banner.Parent = gui
local skipEntrance = button("PularCena", "Pular cena", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -18), UDim2.fromOffset(144, 44))
skipEntrance.Visible = false
-- Troca de aula: faixa grande com o nome da nova fase.
local stageBanner = Instance.new("TextLabel")
stageBanner.Name = "FaseNova"
stageBanner.AnchorPoint = Vector2.new(0.5, 0.5)
stageBanner.Position = UDim2.fromScale(0.5, 0.38)
stageBanner.Size = UDim2.new(0.9, 0, 0, 84)
stageBanner.BackgroundColor3 = Color3.new(1, 1, 1)
stageBanner.TextColor3 = UITheme.Colors.Accent
stageBanner.Font = UITheme.Fonts.Title
stageBanner.TextScaled = true
stageBanner.Visible = false
backdrop(stageBanner, 18, 3, 0.4)
local stageFit = Instance.new("UISizeConstraint")
stageFit.MaxSize = Vector2.new(560, 84)
stageFit.Parent = stageBanner
stageBanner.Parent = gui
local lastStage = nil
local function showStage()
	local number = ReplicatedStorage:GetAttribute("Stage")
	local playing = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Playing
	if not number or not playing then
		lastStage = nil
		return
	end
	if number == lastStage then
		return
	end
	lastStage = number
	stageBanner.Text = `🔔 Aula {number}: {ReplicatedStorage:GetAttribute("StageName")}`
	stageBanner.Visible = true
	local token = os.clock()
	stageBanner:SetAttribute("Token", token)
	task.delay(Config.STAGE_TRANSITION, function()
		if stageBanner:GetAttribute("Token") == token then
			stageBanner.Visible = false
		end
	end)
end
ReplicatedStorage:GetAttributeChangedSignal("Stage"):Connect(showStage)
ReplicatedStorage:GetAttributeChangedSignal(RoundState.ATTR_STATE):Connect(showStage)

local function restoreCamera(camera)
	camera = camera or Workspace.CurrentCamera
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if camera and humanoid then
		camera.CameraSubject = humanoid
	end
end

local sceneConnection, sceneCamera, previousSelection
local skipped = false
local function endScene()
	if sceneConnection then
		sceneConnection:Disconnect()
		sceneConnection = nil
	end
	if GuiService.SelectedObject == skipEntrance then
		GuiService.SelectedObject = if previousSelection and previousSelection:IsDescendantOf(playerGui) then previousSelection else nil
	end
	previousSelection = nil
	banner.Visible, skipEntrance.Visible = false, false
	if sceneCamera then
		local camera = Workspace.CurrentCamera
		if camera and camera == sceneCamera and camera.CameraType == Enum.CameraType.Scriptable then
			restoreCamera(camera)
			camera.CameraType = Enum.CameraType.Custom
		end
		sceneCamera = nil
	end
	SoundPlayer.stop("DoorOpen")
end

local function skipScene()
	if sceneConnection then
		-- Pular só devolve a câmera; o servidor termina a entrada para todos.
		skipped = true
		endScene()
	end
end
skipEntrance.Activated:Connect(skipScene)
player.CharacterRemoving:Connect(skipScene)

local function updateScene()
	local role = player:GetAttribute("Role")
	if ReplicatedStorage:GetAttribute("Cutscene") ~= "Entrada" then
		skipped = false
		endScene()
		return
	end
	if role ~= "Aluno" and role ~= "Professor" then
		endScene()
		return
	end
	if skipped or sceneConnection then
		return
	end
	banner.Visible, skipEntrance.Visible = true, true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		previousSelection = GuiService.SelectedObject
		GuiService.SelectedObject = skipEntrance
	end
	local map = Workspace:FindFirstChild("MapaAtivo")
	local entry = map and map:FindFirstChild("Entrada", true)
	local middle = map and map:FindFirstChild("EntradaSala", true)
	local door = map and map:FindFirstChild("PortaEntradaProfessor")
	if door then
		SoundPlayer.play("DoorOpen")
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = if map then { map } else {}
	local root
	sceneConnection = RunService.PreRender:Connect(function(dt)
		if not root or not root.Parent then
			local actor = professor()
			root = actor and actor.character:FindFirstChild("HumanoidRootPart")
		end
		local camera = Workspace.CurrentCamera
		if not root or not camera then
			return
		end
		local center = root.Position + Vector3.new(0, 1.2, 0)
		local offset = Vector3.new(if root.Position.X > 0 then -14 else 14, 4.6, 1.5)
		if entry and middle and (middle.Position - entry.Position).Magnitude > 0.1 then
			local forward = (middle.Position - entry.Position).Unit
			offset = forward * 12 + forward:Cross(Vector3.yAxis) * 5.2 + Vector3.new(0, 4, 0)
			if door and (root.Position - middle.Position).Magnitude < (middle.Position - entry.Position).Magnitude then
				local doorway = door:GetPivot().Position + Vector3.new(0, 4.3, 0) + forward:Cross(Vector3.yAxis) * 3.3
				center = center:Lerp(doorway, 0.35)
			end
		end
		local hit = Workspace:Raycast(center, offset, params)
		local eye = if hit then hit.Position - offset.Unit * 0.35 else center + offset
		local goal = CFrame.lookAt(eye, center)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = if camera == sceneCamera then camera.CFrame:Lerp(goal, 1 - math.exp(-9 * dt)) else goal
		camera.Focus = CFrame.new(center)
		sceneCamera = camera
	end)
end
ReplicatedStorage:GetAttributeChangedSignal("Cutscene"):Connect(updateScene)
player:GetAttributeChangedSignal("Role"):Connect(updateScene)
updateScene()

-- Espectador: quem foi eliminado pode assistir aos outros participantes.
local spectateButton =
	button("Assistir", "Assistir", Vector2.new(1, 1), UDim2.new(0.98, 0, 1, -122), UDim2.fromOffset(130, 42))
spectateButton.Visible = false
local spectateIndex = 0
spectateButton.Activated:Connect(function()
	local options = {}
	for _, actor in actors() do
		local role = actor.holder:GetAttribute("Role")
		if actor.holder ~= player and (role == "Aluno" or role == "Professor") and not actor.holder:GetAttribute("Eliminado") then
			table.insert(options, actor)
		end
	end
	if #options == 0 then
		restoreCamera()
		return
	end
	spectateIndex = spectateIndex % #options + 1
	local humanoid = options[spectateIndex].character and options[spectateIndex].character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		Workspace.CurrentCamera.CameraSubject = humanoid
	end
end)

-- Habilidades: botões (toque e mouse) e InputContext (teclado e controle).
local abilityButtons = {}
local ABILITY_ICONS = {
	VirarRapido = "🔄",
	ChamarAtencao = "📣",
	Inspecionar = "🎒",
	CorridaGinasio = "👟",
	Distracao = "💥",
	Corrida = "🏃",
	Vigiar = "👀",
}
for slot = 1, 3 do
	local result = button(
		"Habilidade" .. slot,
		"",
		Vector2.new(1, 1),
		UDim2.new(0.98, 0, 1, -122 - (slot - 1) * 52),
		UDim2.fromOffset(185, 44)
	)
	result.Visible = false
	abilityButtons[slot] = result
end
local function abilityOf(slot)
	return AbilityDefinitions.forSlot(
		player:GetAttribute("Role"),
		slot,
		ReplicatedStorage:GetAttribute("FlagraPorContato") == true
	)
end
local function useSlot(slot)
	if ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Playing and abilityOf(slot) then
		ReplicatedStorage:WaitForChild("UseAbility"):FireServer(slot)
	end
end
for slot, abilityButton in abilityButtons do
	abilityButton.Activated:Connect(function()
		useSlot(slot)
	end)
end
task.spawn(function()
	local context = ReplicatedStorage:WaitForChild("Habilidades")
	for slot = 1, 3 do
		context:WaitForChild("Habilidade" .. slot).Pressed:Connect(function()
			useSlot(slot)
		end)
	end
end)
local abilityElapsed = 0
RunService.Heartbeat:Connect(function(dt)
	abilityElapsed += dt
	if abilityElapsed < 0.2 then
		return
	end
	abilityElapsed = 0
	local playing = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Playing
		and not player:GetAttribute("Eliminado")
	for slot, abilityButton in abilityButtons do
		local id = playing and abilityOf(slot)
		abilityButton.Visible = id ~= nil and id ~= false
		if id then
			local definition = AbilityDefinitions.Defs[id]
			local left = (player:GetAttribute("Cd_" .. id) or 0) - Workspace:GetServerTimeNow()
			local key = if slot == 1 then "Q" elseif slot == 2 then "R" else "F"
			local icon = ABILITY_ICONS[id] or "✨"
			abilityButton.Text = if left > 0
				then `{icon} {definition.Name} ({math.ceil(left)}s)`
				else `{icon} {definition.Name} [{key}]`
			UITheme.setColor(abilityButton, if left > 0 then Color3.fromRGB(80, 90, 96) else UITheme.Colors.Info)
		end
	end
end)

-- Votação do mapa durante a contagem da sala.
local voteFrame = Instance.new("Frame")
voteFrame.Name = "Votacao"
voteFrame.AnchorPoint = Vector2.new(0.5, 0)
voteFrame.Position = UDim2.new(0.5, 0, 0.02, 180)
voteFrame.Size = UDim2.new(0.94, 0, 0, 196)
voteFrame.BackgroundTransparency = 1
local voteFit = Instance.new("UISizeConstraint")
voteFit.MaxSize = Vector2.new(600, 196)
voteFit.Parent = voteFrame
voteFrame.Visible = false
voteFrame.Parent = gui
local voteLayout = Instance.new("UIListLayout")
voteLayout.FillDirection = Enum.FillDirection.Horizontal
voteLayout.Padding = UDim.new(0, 8)
voteLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
voteLayout.SortOrder = Enum.SortOrder.LayoutOrder
voteLayout.Parent = voteFrame
local renderedMapOptions = nil
local function refreshVotes()
	local list = ReplicatedStorage:GetAttribute("MapOptions")
	local open = list ~= nil
		and ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Intermission
		and player:GetAttribute("FilaTexto") ~= nil
	voteFrame.Visible = open
	if not open then
		return
	end
	local options = string.split(list, ",")
	if list ~= renderedMapOptions then
		for _, child in voteFrame:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for index, name in options do
			local choice = UITheme.button(voteFrame, "Voto_" .. name, "")
			choice.Size = UDim2.new(1 / #options, -8, 1, 0)
			choice.LayoutOrder = index
			choice.TextScaled = false
			-- Cartão: planta do mapa, nome, descrição e votos.
			local card = Config.MAP_CARDS[name]
			local plan = Instance.new("Frame")
			plan.Name = "Planta"
			plan.AnchorPoint = Vector2.new(0.5, 0)
			plan.Position = UDim2.new(0.5, 0, 0, 8)
			plan.Size = UDim2.new(1, -20, 0, 74)
			plan.BackgroundColor3 = UITheme.Colors.Board
			UITheme.corner(plan, 8)
			plan.Parent = choice
			for _, room in card and card.Rooms or {} do
				local block = Instance.new("Frame")
				block.Position = UDim2.new(room[1], 3, room[2], 3)
				block.Size = UDim2.new(room[3], -6, room[4], -6)
				block.BackgroundColor3 = card.Color
				block.BorderSizePixel = 0
				UITheme.corner(block, 4)
				block.Parent = plan
			end
			local title = UITheme.text(choice, "Nome", "", 19, UITheme.Fonts.Title)
			title.Position = UDim2.new(0, 6, 0, 88)
			title.Size = UDim2.new(1, -12, 0, 24)
			local about = UITheme.text(choice, "Descricao", card and card.Text or "", 12, UITheme.Fonts.Body)
			about.Position = UDim2.new(0, 8, 0, 114)
			about.Size = UDim2.new(1, -16, 0, 56)
			local tally = UITheme.text(choice, "Votos", "", 14, UITheme.Fonts.Strong, UITheme.Colors.Accent)
			tally.Position = UDim2.new(0, 6, 1, -24)
			tally.Size = UDim2.new(1, -12, 0, 18)
			choice.Activated:Connect(function()
				ReplicatedStorage:WaitForChild("VoteMap"):FireServer(name)
			end)
		end
		renderedMapOptions = list
	end
	local best = 0
	for _, name in options do
		best = math.max(best, ReplicatedStorage:GetAttribute("Votos_" .. name) or 0)
	end
	for _, name in options do
		local choice = voteFrame["Voto_" .. name]
		local count = ReplicatedStorage:GetAttribute("Votos_" .. name) or 0
		choice.Nome.Text = Config.MAP_NAMES[name] or name
		choice.Votos.Text = if best > 0 and count == best then `★ na frente · {count}` else `{count} voto{if count == 1 then "" else "s"}`
		local color = if player:GetAttribute("Voto") == name then UITheme.Colors.Good else UITheme.Colors.Info
		if choice:GetAttribute("Base") ~= color then
			UITheme.setColor(choice, color)
		end
	end
end
ReplicatedStorage.AttributeChanged:Connect(function(name)
	if name == "MapOptions" or name == RoundState.ATTR_STATE or string.sub(name, 1, 6) == "Votos_" then
		refreshVotes()
	end
end)
player:GetAttributeChangedSignal("Voto"):Connect(refreshVotes)
player:GetAttributeChangedSignal("FilaTexto"):Connect(refreshVotes)

local catchButton =
	button("Flagrar", "FLAGRAR", Vector2.new(0, 1), UDim2.new(0, 160, 1, -24), UDim2.fromOffset(118, 48))
UITheme.setColor(catchButton, UITheme.Colors.Bad)
catchButton.Visible = false
catchButton.Activated:Connect(function()
	if ReplicatedStorage:GetAttribute("FlagraPorContato") then
		return
	end
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		return
	end
	local candidate, bestDot = nil, Config.CATCH_VIEW_DOT
	for _, actor in actors() do
		local other = actor.holder
		local target = actor.character and actor.character:FindFirstChild("HumanoidRootPart")
		if other:GetAttribute("Role") == "Aluno" and (other:GetAttribute("FazendoTarefa") or other:GetAttribute("Bilhete")) and target then
			local direction = target.Position - myRoot.Position
			if direction.Magnitude > 0 and direction.Magnitude <= Config.CATCH_DISTANCE then
				local dot = myRoot.CFrame.LookVector:Dot(direction.Unit)
				if dot > bestDot then
					bestDot, candidate = dot, actor.target
				end
			end
		end
	end
	if candidate then
		ReplicatedStorage:WaitForChild("RequestCatch"):FireServer(candidate)
	end
end)

-- Esconder-se: aviso, barra do tempo restante e botão para sair (toque, mouse e tecla F).
local hideCard = UITheme.card(gui, "Escondido", UDim2.fromOffset(250, 78))
hideCard.AnchorPoint = Vector2.new(0.5, 1)
hideCard.Position = UDim2.new(0.5, 0, 1, -92)
hideCard.Visible = false
local hideTitle = UITheme.text(hideCard, "Titulo", "Você está escondido", 18, UITheme.Fonts.Title, UITheme.Colors.Accent)
hideTitle.Position = UDim2.new(0, 10, 0, 6)
hideTitle.Size = UDim2.new(1, -20, 0, 22)
local hideBack = Instance.new("Frame")
hideBack.Name = "Tempo"
hideBack.Position = UDim2.new(0, 12, 0, 32)
hideBack.Size = UDim2.new(1, -24, 0, 6)
hideBack.BackgroundColor3 = Color3.fromRGB(14, 22, 26)
hideBack.BorderSizePixel = 0
UITheme.corner(hideBack, 3)
hideBack.Parent = hideCard
local hideFill = Instance.new("Frame")
hideFill.Name = "Preenchimento"
hideFill.Size = UDim2.fromScale(1, 1)
hideFill.BackgroundColor3 = UITheme.Colors.Info
hideFill.BorderSizePixel = 0
UITheme.corner(hideFill, 3)
hideFill.Parent = hideBack
local hideLeave = UITheme.button(hideCard, "Sair", "Sair [F]", UITheme.Colors.Good)
hideLeave.AnchorPoint = Vector2.new(0.5, 1)
hideLeave.Position = UDim2.new(0.5, 0, 1, -6)
hideLeave.Size = UDim2.fromOffset(120, 30)
local function leaveHiding()
	if player:GetAttribute("Escondido") then
		ReplicatedStorage:WaitForChild("HideExit"):FireServer()
	end
end
hideLeave.Activated:Connect(leaveHiding)
UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.F and not processed then
		leaveHiding()
	end
end)
RunService.RenderStepped:Connect(function()
	local isHidden = player:GetAttribute("Escondido") == true
	hideCard.Visible = isHidden
	if isHidden then
		local untilTime = player:GetAttribute("EscondidoAte") or 0
		local fraction = math.clamp((untilTime - Workspace:GetServerTimeNow()) / Config.HIDE_MAX, 0, 1)
		hideFill.Size = UDim2.fromScale(fraction, 1)
		hideFill.BackgroundColor3 = if fraction < 0.3 then UITheme.Colors.Bad else UITheme.Colors.Info
	end
end)

ReplicatedStorage:WaitForChild("GameFeedback").OnClientEvent:Connect(SoundPlayer.play)
Minigame.init(gui)
ReplicatedStorage:GetAttributeChangedSignal(RoundState.ATTR_STATE):Connect(function()
	local state = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE)
	if state == RoundState.Playing then
		SoundPlayer.play("Bell")
	elseif state == RoundState.Ending then
		SoundPlayer.play("Success")
	end
end)

-- Eventos aleatórios: faixa de aviso e escurecimento no apagão.
local eventBanner = Instance.new("TextLabel")
eventBanner.Name = "Evento"
eventBanner.AnchorPoint = Vector2.new(0.5, 0)
eventBanner.Position = UDim2.new(0.5, 0, 0.02, 178)
eventBanner.Size = UDim2.new(0.86, 0, 0, 36)
local eventFit = Instance.new("UISizeConstraint")
eventFit.MaxSize = Vector2.new(290, 36)
eventFit.Parent = eventBanner
eventBanner.BackgroundColor3 = UITheme.Colors.Info
eventBanner.TextColor3 = Color3.new(1, 1, 1)
eventBanner.Font = UITheme.Fonts.Title
eventBanner.TextScaled = true
eventBanner.Visible = false
UITheme.corner(eventBanner, 10)
UITheme.stroke(eventBanner, Color3.new(1, 1, 1), 2, 0.5)
eventBanner.Parent = gui
local Lighting = game:GetService("Lighting")
local lightingBase, lastWarning, darkBefore
local function updateEvent()
	local role = player:GetAttribute("Role")
	local inRound = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Playing
		and (role == "Aluno" or role == "Professor") and not player:GetAttribute("Eliminado")
	local warning = inRound and ReplicatedStorage:GetAttribute("EventoAviso")
	local current = inRound and ReplicatedStorage:GetAttribute("EventoAtual")
	local kind = current or warning
	if kind == "Apagao" then
		eventBanner.Text = if current then "Apagão · Visão reduzida" else "⚠ Apagão em instantes"
	elseif kind == "Chamada" then
		eventBanner.Text = if current then "Chamada · Vigia todos os lados" else "⚠ Chamada surpresa"
	end
	eventBanner.BackgroundColor3 = if current then UITheme.Colors.Bad else UITheme.Colors.Board
	eventBanner.TextColor3 = if current then UITheme.Colors.Chalk else UITheme.Colors.Accent
	eventBanner.Visible = kind == "Apagao" or kind == "Chamada"
	if inRound and warning and warning ~= lastWarning then
		SoundPlayer.play("EventWarning")
	elseif not inRound and lastWarning then
		SoundPlayer.stop("EventWarning")
	end
	lastWarning = warning
	local dark = current == "Apagao"
	if dark and not darkBefore then
		lightingBase = { Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
		UITheme.tween(Lighting, 0.5, { Brightness = 0.4, Ambient = Color3.fromRGB(25, 28, 45), OutdoorAmbient = Color3.fromRGB(25, 28, 45) })
	elseif not dark and lightingBase then
		UITheme.tween(Lighting, 0.5, lightingBase)
		lightingBase = nil
	end
	darkBefore = dark
end
for _, name in { "EventoAviso", "EventoAtual" } do
	ReplicatedStorage:GetAttributeChangedSignal(name):Connect(updateEvent)
end
ReplicatedStorage:GetAttributeChangedSignal(RoundState.ATTR_STATE):Connect(updateEvent)
player:GetAttributeChangedSignal("Role"):Connect(updateEvent)
player:GetAttributeChangedSignal("Eliminado"):Connect(updateEvent)
updateEvent()

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.1 then
		return
	end
	elapsed = 0
	alert.Visible = false
	if
		ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) ~= RoundState.Playing
		or player:GetAttribute("Role") ~= "Aluno"
		or player:GetAttribute("Eliminado")
	then
		TeacherPresence.clear()
		return
	end
	local target = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not target then
		TeacherPresence.clear()
		return
	end
	local actor = professor()
	local from = actor and actor.character:FindFirstChild("HumanoidRootPart")
	TeacherPresence.update(target, from)
	if not from or actor.holder:GetAttribute("DeCostas") then
		return
	end
	local event = ReplicatedStorage:GetAttribute("EventoAtual")
	local direction = target.Position - from.Position
	if
		direction.Magnitude > 0
		and direction.Magnitude <= Config.CATCH_DISTANCE * (if event == "Apagao" then Config.BLACKOUT_VISION else 1)
		and from.CFrame.LookVector:Dot(direction.Unit) >= (if event == "Chamada" then -1 else Config.CATCH_VIEW_DOT)
	then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { actor.character }
		local hit = Workspace:Raycast(from.Position, direction, params)
		alert.Visible = not hit or hit.Instance:IsDescendantOf(player.Character)
	end
end)

local function updatePrompt(prompt)
	if not prompt:IsA("ProximityPrompt") then
		return
	end
	local role = player:GetAttribute("Role")
	local eliminated = player:GetAttribute("Eliminado")
	local requiredRole = prompt:GetAttribute("RequiredRole")
	if requiredRole then
		prompt.Enabled = role == requiredRole and not eliminated
		-- Quem já teve este bilhete (inclusive o portador) não pode recebê-lo de novo.
		if prompt.Name == "PassarBilhete" and player:GetAttribute("JaTeveBilhete") then
			prompt.Enabled = false
		end
	end
end

local function refreshPrompts()
	for _, instance in Workspace:GetDescendants() do
		if instance:IsA("ProximityPrompt") then
			updatePrompt(instance)
		end
	end
end

-- A dica aparece quando muda e some sozinha: o HUD fica só com papel, meta, advertências e relógio.
local HINT_SECONDS = 9
local lastHint, hintUntil, hintToken = "", 0, 0
local function showHint(timed, queue)
	local text = instructions.Text
	if text ~= lastHint then
		lastHint, hintUntil = text, os.clock() + HINT_SECONDS
		hintToken += 1
		local token = hintToken
		task.delay(HINT_SECONDS + 0.1, function()
			if token == hintToken then
				showHint(clock.Visible, player:GetAttribute("FilaTexto"))
			end
		end)
	end
	instructions.Visible = showTips and text ~= "" and os.clock() < hintUntil
	local height = if instructions.Visible then 130 elseif not timed and not queue then 76 else 84
	panel.Size = UDim2.new(1, -116, 0, height)
end

local function update()
	local state = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE)
	local timeLeft = ReplicatedStorage:GetAttribute(RoundState.ATTR_TIME_LEFT) or 0
	local role = player:GetAttribute("Role") or "Espectador"
	local done = ReplicatedStorage:GetAttribute("TasksDone") or 0
	local goal = ReplicatedStorage:GetAttribute("TasksGoal") or 0
	local contactClass = ReplicatedStorage:GetAttribute("FlagraPorContato") == true
	catchButton.Visible = state == RoundState.Playing and role == "Professor" and not contactClass
	local canSpectate = state == RoundState.Playing and player:GetAttribute("Eliminado") == true
	if spectateButton.Visible and not canSpectate then
		restoreCamera()
	end
	spectateButton.Visible = canSpectate
	progress.Visible = state == RoundState.Playing and goal > 0
	updateProgress(if progress.Visible then math.clamp(done / math.max(goal, 1), 0, 1) else 0)
	clock.Visible = state == RoundState.Playing or state == RoundState.Intermission or state == RoundState.Ending
	clock.Text = string.format("%d:%02d", math.floor(timeLeft / 60), timeLeft % 60)
	local urgent = state == RoundState.Playing and timeLeft <= 10
	clock.TextColor3 = if urgent then UITheme.Colors.Chalk else UITheme.Colors.Accent
	clock.BackgroundColor3 = if urgent then UITheme.Colors.Bad else UITheme.Colors.Board
	local headerInset = if clock.Visible then 132 else 44
	title.Size = UDim2.new(1, -headerInset, 0, 33)
	detail.Size = UDim2.new(1, -headerInset, 0, 22)
	local queue = player:GetAttribute("FilaTexto")

	local roleColor = if state == RoundState.Playing and role == "Professor" then UITheme.Colors.BadText
		elseif state == RoundState.Playing and role == "Aluno" then UITheme.Colors.GoodText
		else UITheme.Colors.Accent
	roleLine.BackgroundColor3 = roleColor
	detail.TextColor3 = roleColor
	if state == RoundState.Playing then
		local stageNumber = ReplicatedStorage:GetAttribute("Stage")
		title.Text = if stageNumber
			then `Aula {stageNumber}/{ReplicatedStorage:GetAttribute("StageCount")} · {ReplicatedStorage:GetAttribute("StageName")}`
			else "Aula em andamento"
		if player:GetAttribute("Eliminado") then
			detail.Text = "Você foi para a diretoria!"
			instructions.Text = "Aguarde o fim da rodada."
		elseif role == "Professor" then
			detail.Text = `🍎 Professor   👥 {ReplicatedStorage:GetAttribute("StudentsRemaining") or 0} na aula`
			local input = UserInputService.PreferredInput
			if contactClass then
				instructions.Text = "Encoste nos alunos dentro das linhas da quadra. Use Correr na quadra para arrancar."
			elseif input == Enum.PreferredInput.Touch then
				instructions.Text = "Toque no aluno ou em FLAGRAR. Use a ação no quadro para escrever."
			elseif input == Enum.PreferredInput.Gamepad then
				instructions.Text =
					"Aponte para o aluno e use o botão de interação. Use a ação exibida no quadro."
			else
				instructions.Text =
					"Clique em um aluno fazendo bagunça para flagrar. Segure E no quadro para escrever."
			end
		elseif role == "Aluno" then
			local strikes = player:GetAttribute("Advertencias") or 0
			detail.Text = `🎓 Aluno   📝 {done}/{goal}   ⚠ {string.rep("●", strikes)}{string.rep("○", math.max(Config.MAX_STRIKES - strikes, 0))}`
			instructions.Text = ReplicatedStorage:GetAttribute("StageHint") or "Faça as tarefas nas carteiras e na mesa, mas cuidado com o professor!"
		else
			detail.Text = "Você está no lobby"
			instructions.Text = "Aguarde a próxima rodada."
		end
		if player:GetAttribute("Atencao") then
			instructions.Text = "O professor chamou sua atenção! Você não pode começar tarefas por instantes."
		elseif player:GetAttribute("Distraido") then
			instructions.Text = "O barulho distraiu você! Não dá para flagrar por instantes."
		end
	elseif state == RoundState.Ending then
		local winner = ReplicatedStorage:GetAttribute(RoundState.ATTR_WINNER)
		title.Text = if winner == "Students"
			then "Os alunos venceram!"
			elseif winner == "Teacher" then "O professor venceu!"
			else "Rodada encerrada"
		local reached = ReplicatedStorage:GetAttribute("StageReached")
		detail.Text = if reached
			then `Aulas: {reached}/{ReplicatedStorage:GetAttribute("StageCount") or 4} • Flagras: {ReplicatedStorage:GetAttribute("Catches") or 0}`
			else `Tarefas: {done}/{goal} • Flagras: {ReplicatedStorage:GetAttribute("Catches") or 0}`
		instructions.Text = "Próxima rodada em breve."
	elseif state == RoundState.Intermission then
		title.Text = "Preparando a aula"
		if queue then
			detail.Text = "Sua sala vai começar. O professor será sorteado!"
			instructions.Text = "Fique no quadrado até a contagem terminar."
		else
			detail.Text = "Outra sala está começando"
			instructions.Text = "Pise em um quadrado para entrar na fila da próxima."
		end
	else
		title.Text = "Escolha uma sala"
		if queue then
			detail.Text = string.gsub(queue, "\n", " • ")
			instructions.Text = "Fique no quadrado. O professor será sorteado entre os jogadores da sala."
		else
			detail.Text = "Pise em um quadrado para entrar na fila."
			instructions.Text = ""
		end
	end
	showHint(clock.Visible, queue)
end

for _, name in
	{
		RoundState.ATTR_STATE,
		RoundState.ATTR_TIME_LEFT,
		RoundState.ATTR_WINNER,
		"TasksDone",
		"TasksGoal",
		"StudentsRemaining",
		"Catches",
		"FlagraPorContato",
		"Stage",
		"StageHint",
	}
do
	ReplicatedStorage:GetAttributeChangedSignal(name):Connect(update)
end
Effects.init(gui)
Results.init(gui)
ReplicatedStorage:WaitForChild("GameFeedback").OnClientEvent:Connect(function(name)
	if name == "Caught" and player:GetAttribute("Role") == "Professor" then
		Effects.flash(UITheme.Colors.Accent) -- acertou o flagra
	elseif name == "Caught" then
		Effects.flash(UITheme.Colors.BadText)
		Effects.shake(0.7, 0.35)
	elseif name == "Success" then
		Effects.flash(UITheme.Colors.GoodText)
	elseif name == "Bell" and ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE) == RoundState.Playing then
		Effects.flash(UITheme.Colors.Accent)
	end
end)
for _, name in { "Role", "Advertencias", "Eliminado", "FilaTexto", "Atencao", "Distraido", "JaTeveBilhete" } do
	player:GetAttributeChangedSignal(name):Connect(function()
		update()
		if name ~= "Advertencias" then
			refreshPrompts()
		end
	end)
end
Workspace.DescendantAdded:Connect(function(instance)
	if instance:IsA("ProximityPrompt") then
		task.defer(updatePrompt, instance)
	end
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
update()
refreshPrompts()
print(`[Worst-Students] Cliente iniciado para {player.Name}`)
