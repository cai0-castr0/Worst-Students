--!nonstrict
-- Identidade visual "caderno escolar": folhas de papel presas com fita, lousa de moldura de madeira,
-- tinta escura grossa e botões gordinhos que afundam ao apertar.
local TweenService = game:GetService("TweenService")

local UITheme = {
	Colors = {
		Ink = Color3.fromRGB(38, 32, 52), -- contorno e texto sobre papel
		Paper = Color3.fromRGB(255, 247, 228),
		PaperDim = Color3.fromRGB(238, 225, 196),
		Chalk = Color3.fromRGB(250, 241, 219), -- texto sobre lousa
		Muted = Color3.fromRGB(108, 96, 118), -- texto secundário sobre papel
		Title = Color3.fromRGB(52, 66, 152), -- caneta azul
		Accent = Color3.fromRGB(255, 196, 48), -- giz amarelo / marca-texto
		Good = Color3.fromRGB(52, 166, 100),
		GoodText = Color3.fromRGB(24, 122, 74),
		Bad = Color3.fromRGB(224, 72, 60),
		BadText = Color3.fromRGB(188, 44, 38),
		Info = Color3.fromRGB(60, 130, 220),
		Off = Color3.fromRGB(148, 140, 160),
		Board = Color3.fromRGB(32, 70, 60),
		BoardLight = Color3.fromRGB(46, 94, 78),
		Wood = Color3.fromRGB(170, 112, 62),
		Tape = Color3.fromRGB(255, 214, 110),
	},
	Fonts = {
		Title = Enum.Font.FredokaOne,
		Body = Enum.Font.Nunito,
		Strong = Enum.Font.FredokaOne,
	},
}

local Colors = UITheme.Colors

function UITheme.corner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if typeof(radius) == "UDim" then radius else UDim.new(0, radius or 12)
	corner.Parent = parent
	return corner
end

function UITheme.stroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Colors.Ink
	stroke.Thickness = thickness or 3
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

function UITheme.gradient(parent, top, bottom)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(top, bottom)
	gradient.Rotation = 90
	gradient.Parent = parent
	return gradient
end

local function frame(parent, name, size, color)
	local result = Instance.new("Frame")
	result.Name = name
	result.Size = size
	result.BackgroundColor3 = color
	result.BorderSizePixel = 0
	result.Parent = parent
	return result
end

-- Pedaço de fita adesiva na borda de cima.
function UITheme.tape(parent, x, rotation)
	local tape = frame(parent, "Fita", UDim2.fromOffset(62, 18), Colors.Tape)
	tape.AnchorPoint = Vector2.new(0.5, 0.5)
	tape.Position = UDim2.new(x or 0.5, 0, 0, 0)
	tape.Rotation = rotation or -4
	tape.BackgroundTransparency = 0.2
	tape.ZIndex = 5
	return tape
end

-- Folha de papel com contorno de tinta e fita.
function UITheme.card(parent, name, size)
	local card = frame(parent, name, size, Colors.Paper)
	UITheme.corner(card, 14)
	UITheme.stroke(card, Colors.Ink, 3)
	UITheme.tape(card)
	return card
end

-- Lousa com moldura de madeira (avisos grandes e cabeçalho).
function UITheme.board(parent, name, size, className)
	local board = Instance.new(className or "Frame")
	board.Name = name
	board.Size = size
	board.BackgroundColor3 = Colors.Board
	board.BorderSizePixel = 0
	UITheme.corner(board, 10)
	UITheme.stroke(board, Colors.Wood, 5)
	if board:IsA("TextLabel") then
		board.Font = UITheme.Fonts.Title
		board.TextColor3 = Colors.Chalk
		board.TextWrapped = true
	end
	board.Parent = parent
	return board
end

function UITheme.text(parent, name, text, size, font, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextSize = size
	label.Font = font or UITheme.Fonts.Body
	label.TextColor3 = color or Colors.Ink
	label.TextWrapped = true
	label.Parent = parent
	return label
end

-- TextScaled com teto, para o texto não estourar em telas pequenas.
function UITheme.fit(label, maxSize)
	label.TextScaled = true
	local limit = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.Parent = label
	return label
end

function UITheme.tween(object, seconds, goal, style)
	local tween = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	tween:Play()
	return tween
end

-- "Salta" para chamar atenção (entrada de janelas e avisos).
function UITheme.pop(object, from)
	local scale = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = object
	local target = scale.Scale
	scale.Scale = target * (from or 0.7)
	UITheme.tween(scale, 0.3, { Scale = target }, Enum.EasingStyle.Back)
end

-- Botão gordinho: faixa escura embaixo dá o relevo; ao apertar ele afunda.
function UITheme.button(parent, name, text, color)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.AutoButtonColor = false
	button.BackgroundColor3 = color or Colors.Info
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextStrokeColor3 = Colors.Ink
	button.TextStrokeTransparency = 0.35
	button.Font = UITheme.Fonts.Strong
	button.TextScaled = true
	button.Selectable = true
	UITheme.corner(button, 14)
	UITheme.stroke(button, Colors.Ink, 3)
	local lip = Instance.new("UIGradient")
	lip.Rotation = 90
	lip.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.82, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.83, Color3.fromRGB(176, 170, 186)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 170, 186)),
	})
	lip.Parent = button
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 24
	limit.Parent = button
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 5), UDim.new(0, 8)
	padding.Parent = button
	local press = Instance.new("UIScale")
	press.Parent = button
	button:SetAttribute("Base", button.BackgroundColor3)
	local function base()
		return button:GetAttribute("Base")
	end
	button.MouseEnter:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base():Lerp(Color3.new(1, 1, 1), 0.18) })
		UITheme.tween(press, 0.12, { Scale = 1.04 })
	end)
	button.MouseLeave:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base() })
		UITheme.tween(press, 0.12, { Scale = 1 })
	end)
	button.MouseButton1Down:Connect(function()
		UITheme.tween(button, 0.06, { BackgroundColor3 = base():Lerp(Color3.new(0, 0, 0), 0.2) })
		UITheme.tween(press, 0.06, { Scale = 0.93 })
	end)
	button.MouseButton1Up:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base() })
		UITheme.tween(press, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
	button.Parent = parent
	return button
end

-- Troca a cor de um botão do tema (mantém o efeito de passar o mouse coerente).
function UITheme.setColor(button, color)
	button:SetAttribute("Base", color)
	button.BackgroundColor3 = color
end

-- Moeda desenhada (o emoji de moeda não aparece em todos os aparelhos).
function UITheme.coin(parent, size)
	local coin = frame(parent, "Moeda", UDim2.fromOffset(size, size), Colors.Accent)
	UITheme.corner(coin, UDim.new(0.5, 0))
	UITheme.stroke(coin, Colors.Ink, 2)
	local mark = UITheme.text(coin, "Cifra", "$", math.floor(size * 0.7), UITheme.Fonts.Title, Colors.Ink)
	mark.Size = UDim2.fromScale(1, 1)
	return coin
end

return UITheme
