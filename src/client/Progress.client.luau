--!nonstrict
-- Fase 4 no cliente: saldo de moedas, loja de cosméticos, moedas ganhas no resultado,
-- tutorial da primeira partida por papel e aviso quando o progresso não pôde ser carregado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CosmeticDefinitions = require(Shared:WaitForChild("CosmeticDefinitions"))
local UITheme = require(script.Parent:WaitForChild("UITheme"))
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "WorstStudentsProgresso"
gui.ResetOnSpawn = false
gui.DisplayOrder = 2
gui.Parent = player:WaitForChild("PlayerGui")

local function inLobby()
	local role = player:GetAttribute("Role")
	return role == nil or role == "Espectador"
end

-- Saldo e botão da loja (canto superior esquerdo, abaixo da barra do Roblox).
local wallet = UITheme.card(gui, "Carteira", UDim2.fromOffset(150, 44))
wallet.Position = UDim2.fromOffset(12, 64)
local coinsText = UITheme.text(wallet, "Saldo", "🪙 0", 22, UITheme.Fonts.Title, UITheme.Colors.Accent)
coinsText.Size = UDim2.fromScale(1, 1)
local shopButton = UITheme.button(gui, "AbrirLoja", "🛒 Loja", UITheme.Colors.Good)
shopButton.Position = UDim2.fromOffset(12, 114)
shopButton.Size = UDim2.fromOffset(150, 40)

local warning = UITheme.text(gui, "AvisoDados", "", 14, UITheme.Fonts.Strong, UITheme.Colors.BadText)
warning.Position = UDim2.fromOffset(12, 160)
warning.Size = UDim2.fromOffset(240, 40)
warning.TextXAlignment = Enum.TextXAlignment.Left
warning.Visible = false

-- Loja
local shop = UITheme.card(gui, "Loja", UDim2.fromOffset(460, 400))
shop.AnchorPoint = Vector2.new(0.5, 0.5)
shop.Position = UDim2.fromScale(0.5, 0.55)
shop.Visible = false
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(460, 400)
limit.Parent = shop
local scale = Instance.new("UIScale")
scale.Parent = shop
local shopTitle =
	UITheme.text(shop, "Titulo", "Loja de cosméticos", 24, UITheme.Fonts.Title, UITheme.Colors.Accent)
shopTitle.Position = UDim2.fromOffset(16, 10)
shopTitle.Size = UDim2.new(1, -80, 0, 30)
shopTitle.TextXAlignment = Enum.TextXAlignment.Left
local close = UITheme.button(shop, "Fechar", "X", UITheme.Colors.Bad)
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, -12, 0, 10)
close.Size = UDim2.fromOffset(36, 32)
local status = UITheme.text(
	shop,
	"Mensagem",
	"Ganhe moedas fazendo tarefas, flagrando e vencendo.",
	14,
	UITheme.Fonts.Body,
	UITheme.Colors.Muted
)
status.Position = UDim2.new(0, 16, 1, -36)
status.Size = UDim2.new(1, -32, 0, 28)
local list = Instance.new("ScrollingFrame")
list.Name = "Itens"
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.Position = UDim2.fromOffset(12, 48)
list.Size = UDim2.new(1, -24, 1, -92)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ScrollBarThickness = 6
list.Parent = shop
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local rows = {}
local busy = false
local function owned(id)
	local text = player:GetAttribute("Cosmeticos") or ""
	return table.find(string.split(text, ","), id) ~= nil
end

local function refreshShop()
	local coins = player:GetAttribute("Moedas") or 0
	coinsText.Text = `🪙 {coins}`
	for id, row in rows do
		local item = CosmeticDefinitions.ById[id]
		local equipped = player:GetAttribute("Equipado_" .. item.Slot) == id
		if equipped then
			row.action.Text = "Tirar"
			UITheme.setColor(row.action, UITheme.Colors.Bad)
		elseif owned(id) then
			row.action.Text = "Equipar"
			UITheme.setColor(row.action, UITheme.Colors.Info)
		else
			row.action.Text = `🪙 {item.Price}`
			UITheme.setColor(
				row.action,
				if coins >= item.Price then UITheme.Colors.Good else Color3.fromRGB(80, 90, 96)
			)
		end
	end
end

local function request(action, id)
	if busy then
		return
	end
	busy = true
	local ok, result = pcall(function()
		return ReplicatedStorage:WaitForChild("Loja"):InvokeServer(action, id)
	end)
	busy = false
	status.Text = if ok and type(result) == "table"
		then result.Message or ""
		else "A loja não respondeu. Tente de novo."
	status.TextColor3 = if ok
			and type(result) == "table"
			and result.Ok
		then UITheme.Colors.GoodText
		else UITheme.Colors.BadText
	refreshShop()
end

for index, item in CosmeticDefinitions.Items do
	local row = Instance.new("Frame")
	row.Name = item.Id
	row.LayoutOrder = index
	row.Size = UDim2.new(1, -8, 0, 48)
	row.BackgroundColor3 = UITheme.Colors.BoardLight
	row.BorderSizePixel = 0
	UITheme.corner(row, 10)
	row.Parent = list
	local name = UITheme.text(row, "Nome", item.Name, 18, UITheme.Fonts.Strong)
	name.Position = UDim2.fromOffset(12, 4)
	name.Size = UDim2.new(1, -150, 0, 24)
	name.TextXAlignment = Enum.TextXAlignment.Left
	local slot = UITheme.text(
		row,
		"Tipo",
		CosmeticDefinitions.SlotNames[item.Slot],
		13,
		UITheme.Fonts.Body,
		UITheme.Colors.Muted
	)
	slot.Position = UDim2.fromOffset(12, 26)
	slot.Size = UDim2.new(1, -150, 0, 18)
	slot.TextXAlignment = Enum.TextXAlignment.Left
	local action = UITheme.button(row, "Acao", "", UITheme.Colors.Good)
	action.AnchorPoint = Vector2.new(1, 0.5)
	action.Position = UDim2.new(1, -8, 0.5, 0)
	action.Size = UDim2.fromOffset(120, 36)
	action.Activated:Connect(function()
		if player:GetAttribute("Equipado_" .. item.Slot) == item.Id then
			request("Desequipar", item.Slot)
		elseif owned(item.Id) then
			request("Equipar", item.Id)
		else
			request("Comprar", item.Id)
		end
	end)
	rows[item.Id] = { action = action }
end

local function setShop(open)
	shop.Visible = open and inLobby()
	if shop.Visible then
		local viewport = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(viewport.X / 520, viewport.Y / 460), 0.6, 1)
		refreshShop()
	end
end
shopButton.Activated:Connect(function()
	setShop(not shop.Visible)
end)
close.Activated:Connect(function()
	setShop(false)
end)

-- Tutorial da primeira partida em cada papel (cartão lateral; não trava o jogo).
local STEPS = {
	Aluno = {
		"Você é ALUNO. Faça as tarefas com contorno amarelo: segure E ou complete o minigame.",
		"Só faça bagunça quando o professor estiver de costas. O aviso vermelho mostra quando ele olha para você.",
		"Três flagras e você vai para a diretoria. Use as habilidades (Q, R, F) e esconda-se nas carteiras.",
	},
	Professor = {
		"Você é o PROFESSOR. Segure E no quadro para escrever, mas de costas você não vê a turma.",
		"Vire e clique no aluno que estiver fazendo bagunça para dar uma advertência.",
		"Use as habilidades (Q, R, F) e mande todos para a diretoria antes de a turma bater a meta.",
	},
}
local tutorial = UITheme.card(gui, "Tutorial", UDim2.fromOffset(280, 150))
tutorial.AnchorPoint = Vector2.new(0, 0.5)
tutorial.Position = UDim2.new(0, 12, 0.5, 0)
tutorial.Visible = false
local tutorialTitle =
	UITheme.text(tutorial, "Titulo", "Como jogar", 18, UITheme.Fonts.Title, UITheme.Colors.Accent)
tutorialTitle.Position = UDim2.fromOffset(12, 8)
tutorialTitle.Size = UDim2.new(1, -24, 0, 22)
tutorialTitle.TextXAlignment = Enum.TextXAlignment.Left
local tutorialText = UITheme.text(tutorial, "Texto", "", 15, UITheme.Fonts.Body)
tutorialText.Position = UDim2.fromOffset(12, 32)
tutorialText.Size = UDim2.new(1, -24, 0, 70)
tutorialText.TextXAlignment = Enum.TextXAlignment.Left
tutorialText.TextYAlignment = Enum.TextYAlignment.Top
local nextButton = UITheme.button(tutorial, "Proximo", "Próximo", UITheme.Colors.Good)
nextButton.AnchorPoint = Vector2.new(1, 1)
nextButton.Position = UDim2.new(1, -12, 1, -10)
nextButton.Size = UDim2.fromOffset(110, 34)
local tutorialRole, tutorialStep = nil, 1

local function showStep()
	local steps = STEPS[tutorialRole]
	tutorialTitle.Text = `Como jogar ({tutorialStep}/{#steps})`
	tutorialText.Text = steps[tutorialStep]
	nextButton.Text = if tutorialStep == #steps then "Entendi" else "Próximo"
end

local function finishTutorial()
	if tutorialRole then
		ReplicatedStorage:WaitForChild("TutorialConcluido"):FireServer(tutorialRole)
	end
	tutorial.Visible = false
	tutorialRole = nil
end

nextButton.Activated:Connect(function()
	if not tutorialRole then
		return
	end
	if tutorialStep >= #STEPS[tutorialRole] then
		finishTutorial()
	else
		tutorialStep += 1
		showStep()
	end
end)

local function checkTutorial()
	local role = player:GetAttribute("Role")
	local playing = ReplicatedStorage:GetAttribute("RoundState") == "Playing"
	if
		playing
		and STEPS[role]
		and player:GetAttribute("DadosCarregados")
		and player:GetAttribute("Tutorial_" .. role) == false
	then
		if tutorialRole ~= role then
			tutorialRole, tutorialStep = role, 1
			showStep()
		end
		tutorial.Visible = true
	elseif not playing and tutorialRole then
		finishTutorial() -- a partida acabou: conta como visto para não repetir sempre
	else
		tutorial.Visible = false
	end
end

-- Resultado: moedas ganhas na partida.
local earned = UITheme.text(gui, "MoedasGanhas", "", 26, UITheme.Fonts.Title, UITheme.Colors.Accent)
earned.AnchorPoint = Vector2.new(0.5, 0)
earned.Position = UDim2.new(0.5, 0, 0.02, 140)
earned.Size = UDim2.fromOffset(320, 34)
earned.TextStrokeTransparency = 0.4
earned.Visible = false

local function update()
	local state = ReplicatedStorage:GetAttribute("RoundState")
	shopButton.Visible = inLobby()
	if not inLobby() then
		shop.Visible = false
	end
	local gained = player:GetAttribute("MoedasRodada")
	earned.Visible = state == "Ending" and gained ~= nil
	earned.Text = `+{gained or 0} moedas nesta partida`
	local loaded = player:GetAttribute("DadosCarregados")
	warning.Visible = loaded == true and player:GetAttribute("DadosSalvos") == false
	warning.Text = "Não conseguimos carregar seu progresso. Nada será salvo nesta sessão."
	refreshShop()
	checkTutorial()
end

for _, name in
	{
		"Role",
		"Moedas",
		"Cosmeticos",
		"Equipado_Chapeu",
		"Equipado_Mochila",
		"MoedasRodada",
		"DadosCarregados",
		"DadosSalvos",
		"Tutorial_Aluno",
		"Tutorial_Professor",
	}
do
	player:GetAttributeChangedSignal(name):Connect(update)
end
ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(update)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.ButtonSelect and inLobby() then
		setShop(not shop.Visible) -- controle: botão Select abre e fecha a loja
	end
end)
update()
