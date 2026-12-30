--!nonstrict
-- Tela de resultado (M2.4): quem venceu, números da partida e moedas ganhas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UITheme = require(script.Parent:WaitForChild("UITheme"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local Colors = UITheme.Colors

local Results = {}

function Results.init(gui)
	local player = Players.LocalPlayer
	local card = UITheme.card(gui, "Resultado", UDim2.fromOffset(380, 214))
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.56)
	card.Visible = false
	local scale = Instance.new("UIScale")
	scale.Parent = card
	local function line(name, y, height, size, font, color)
		local text = UITheme.text(card, name, "", size, font, color)
		text.Position = UDim2.fromOffset(12, y)
		text.Size = UDim2.new(1, -24, 0, height)
		return text
	end
	local icon = line("Icone", 12, 52, 42, UITheme.Fonts.Title)
	local headline = line("Titulo", 66, 36, 28, UITheme.Fonts.Title, Colors.Accent)
	local summary = line("Resumo", 106, 44, 16, UITheme.Fonts.Strong)
	local coins = line("Moedas", 156, 40, 22, UITheme.Fonts.Title, Colors.GoodText)

	local shown = false
	local function refresh()
		local state = ReplicatedStorage:GetAttribute("RoundState")
		local role = player:GetAttribute("PapelFinal")
		if state ~= "Ending" or not role then
			card.Visible, shown = false, false
			return
		end
		local winner = ReplicatedStorage:GetAttribute("RoundWinner")
		local won = (winner == "Students" and role == "Aluno") or (winner == "Teacher" and role == "Professor")
		if winner == "Students" or winner == "Teacher" then
			icon.Text = if won then "🏆" else "📉"
			headline.Text = if winner == "Students" then "Os alunos venceram!" else "O professor venceu!"
		else
			icon.Text = "🚪"
			headline.Text = "Partida cancelada"
		end
		headline.TextColor3 = if won then Colors.Accent else Colors.BadText
		local catches = ReplicatedStorage:GetAttribute("Catches") or 0
		local reached = ReplicatedStorage:GetAttribute("StageReached")
		local progress = if reached
			then `Aulas: {reached}/{ReplicatedStorage:GetAttribute("StageCount") or 4}`
			else `Tarefas: {ReplicatedStorage:GetAttribute("TasksDone") or 0}/{ReplicatedStorage:GetAttribute("TasksGoal") or 0}`
		summary.Text = if winner == "Students" or winner == "Teacher"
			then `Você era {role}\n📝 {progress}   ·   🚨 Flagras: {catches}`
			else "O professor saiu ou algo deu errado.\nNinguém perdeu nada."
		local earned = player:GetAttribute("MoedasRodada") or 0
		coins.Text = if earned > 0 then `+{earned} moedas 🪙` else ""
		card.Visible = true
		if not shown then
			shown = true
			scale.Scale = 0.6
			UITheme.tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			if won then
				Effects.confetti()
			end
		end
	end
	for _, name in { "RoundState", "RoundWinner" } do
		ReplicatedStorage:GetAttributeChangedSignal(name):Connect(refresh)
	end
	for _, name in { "PapelFinal", "MoedasRodada" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()
end

return Results
