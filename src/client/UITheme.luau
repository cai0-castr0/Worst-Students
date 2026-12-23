--!nonstrict
-- Identidade visual compartilhada: lousa escura, giz amarelo e cores de feedback.
local TweenService = game:GetService("TweenService")

local UITheme = {
	Colors = {
		Board = Color3.fromRGB(19, 38, 40), -- lousa
		BoardLight = Color3.fromRGB(34, 65, 65),
		Chalk = Color3.fromRGB(250, 241, 219),
		Muted = Color3.fromRGB(183, 203, 194),
		Accent = Color3.fromRGB(255, 205, 100), -- giz amarelo
		Good = Color3.fromRGB(40, 126, 89),
		GoodText = Color3.fromRGB(142, 216, 179),
		Bad = Color3.fromRGB(172, 62, 43),
		BadText = Color3.fromRGB(255, 153, 118),
		Info = Color3.fromRGB(39, 91, 133),
	},
	Fonts = {
		Title = Enum.Font.FredokaOne,
		Body = Enum.Font.GothamMedium,
		Strong = Enum.Font.GothamBold,
	},
}

function UITheme.corner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 12)
	corner.Parent = parent
	return corner
end

function UITheme.stroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or UITheme.Colors.Chalk
	stroke.Thickness = thickness or 2
	stroke.Transparency = transparency or 0.6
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

-- Cartão com lousa em degradê, contorno de giz e sombra.
function UITheme.card(parent, name, size)
	local card = Instance.new("Frame")
	card.Name = name
	card.Size = size
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.BorderSizePixel = 0
	UITheme.gradient(card, UITheme.Colors.BoardLight, UITheme.Colors.Board)
	UITheme.corner(card, 16)
	UITheme.stroke(card, UITheme.Colors.Chalk, 2, 0.7)
	card.Parent = parent
	return card
end

function UITheme.text(parent, name, text, size, font, color)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextSize = size
	label.Font = font or UITheme.Fonts.Body
	label.TextColor3 = color or UITheme.Colors.Chalk
	label.TextWrapped = true
	label.Parent = parent
	return label
end

function UITheme.tween(object, seconds, goal, style)
	local tween = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	tween:Play()
	return tween
end

-- Botão com cantos, contorno e resposta ao passar o mouse/apertar.
function UITheme.button(parent, name, text, color)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.AutoButtonColor = false
	button.BackgroundColor3 = color or UITheme.Colors.Info
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = UITheme.Fonts.Strong
	button.TextScaled = true
	button.Selectable = true
	UITheme.corner(button, 12)
	UITheme.stroke(button, Color3.new(1, 1, 1), 2, 0.75)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 26
	limit.Parent = button
	button:SetAttribute("Base", button.BackgroundColor3)
	local function base()
		return button:GetAttribute("Base")
	end
	button.MouseEnter:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base():Lerp(Color3.new(1, 1, 1), 0.18) })
	end)
	button.MouseLeave:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base() })
	end)
	button.MouseButton1Down:Connect(function()
		UITheme.tween(button, 0.06, { BackgroundColor3 = base():Lerp(Color3.new(0, 0, 0), 0.2) })
	end)
	button.MouseButton1Up:Connect(function()
		UITheme.tween(button, 0.12, { BackgroundColor3 = base() })
	end)
	button.Parent = parent
	return button
end

-- Troca a cor de um botão do tema (mantém o efeito de passar o mouse coerente).
function UITheme.setColor(button, color)
	button:SetAttribute("Base", color)
	button.BackgroundColor3 = color
end

return UITheme
