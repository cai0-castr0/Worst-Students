--!nonstrict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local RoundState = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoundState"))
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "WorstStudentsHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.02)
panel.Size = UDim2.new(0.9, 0, 0, 130)
panel.BackgroundColor3 = Color3.fromRGB(28, 39, 52)
panel.BackgroundTransparency = 0.15
panel.Parent = gui
local constraint = Instance.new("UISizeConstraint")
constraint.MaxSize = Vector2.new(560, 130)
constraint.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local function label(name, y, height, size)
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 8, 0, y)
	text.Size = UDim2.new(1, -16, 0, height)
	text.Font = Enum.Font.GothamBold
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextSize = size
	text.TextWrapped = true
	text.Parent = panel
	return text
end
local title = label("Estado", 4, 30, 20)
local detail = label("Papel", 35, 38, 16)
local instructions = label("Instrucoes", 75, 48, 14)
instructions.Font = Enum.Font.Gotham

local function updatePrompt(prompt)
	if not prompt:IsA("ProximityPrompt") then
		return
	end
	local role = player:GetAttribute("Role")
	local eliminated = player:GetAttribute("Eliminado")
	if prompt.Name == "TarefaBolinha" then
		prompt.Enabled = role == "Aluno" and not eliminated
	elseif prompt.Name == "EscreverNoQuadro" then
		prompt.Enabled = role == "Professor"
	end
end

local function update()
	local state = ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE)
	local timeLeft = ReplicatedStorage:GetAttribute(RoundState.ATTR_TIME_LEFT) or 0
	local role = player:GetAttribute("Role") or "Espectador"
	local done = ReplicatedStorage:GetAttribute("TasksDone") or 0
	local goal = ReplicatedStorage:GetAttribute("TasksGoal") or 0
	if state == RoundState.Playing then
		title.Text = `Aula em andamento — {timeLeft}s`
		if player:GetAttribute("Eliminado") then
			detail.Text = "Você foi para a diretoria!"
			instructions.Text = "Aguarde o fim da rodada."
		elseif role == "Professor" then
			detail.Text =
				`Professor • Alunos restantes: {ReplicatedStorage:GetAttribute("StudentsRemaining") or 0}`
			instructions.Text =
				"Clique em um aluno fazendo bagunça para flagrar. Segure E no quadro para escrever."
		elseif role == "Aluno" then
			detail.Text = `Aluno • Tarefas: {done}/{goal} • Advertências: {player:GetAttribute(
				"Advertencias"
			) or 0}`
			instructions.Text = "Segure E em uma carteira para jogar bolinha, mas cuidado com o professor!"
		else
			detail.Text = "Você está no lobby"
			instructions.Text = "Aguarde a próxima rodada."
		end
	elseif state == RoundState.Ending then
		local winner = ReplicatedStorage:GetAttribute(RoundState.ATTR_WINNER)
		title.Text = if winner == "Students"
			then "Os alunos venceram!"
			elseif winner == "Teacher" then "O professor venceu!"
			else "Rodada encerrada"
		detail.Text = `Tarefas: {done}/{goal} • Flagras: {ReplicatedStorage:GetAttribute("Catches") or 0}`
		instructions.Text = `Próxima rodada em breve • {timeLeft}s`
	elseif state == RoundState.Intermission then
		title.Text = `A aula começa em {timeLeft}s`
		detail.Text = "Aguardando o sorteio de papéis"
		instructions.Text = "Prepare-se para aprontar ou manter a ordem!"
	else
		title.Text = "Esperando jogadores"
		detail.Text = "São necessários pelo menos dois jogadores."
		instructions.Text = "Convide um amigo ou teste com dois clientes no Studio."
	end
	for _, instance in Workspace:GetDescendants() do
		if instance:IsA("ProximityPrompt") then
			updatePrompt(instance)
		end
	end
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
	}
do
	ReplicatedStorage:GetAttributeChangedSignal(name):Connect(update)
end
for _, name in { "Role", "Advertencias", "Eliminado" } do
	player:GetAttributeChangedSignal(name):Connect(update)
end
Workspace.DescendantAdded:Connect(function(instance)
	if instance:IsA("ProximityPrompt") then
		task.defer(updatePrompt, instance)
	end
end)
update()
print(`[Worst-Students] Cliente iniciado para {player.Name}`)
