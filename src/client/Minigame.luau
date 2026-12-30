--!nonstrict
-- Painel dos minigames de tarefa. O servidor cria o desafio e decide o resultado;
-- aqui só se mostra e se coleta a entrada (toque, mouse, teclado e controle).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UITheme = require(script.Parent:WaitForChild("UITheme"))
local Rules = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MinigameRules"))
local Colors = UITheme.Colors

local Minigame = {}

local ARROWS = { Up = "▲", Down = "▼", Left = "◀", Right = "▶" }
local KEYS = {
	[Enum.KeyCode.Up] = "Up",
	[Enum.KeyCode.W] = "Up",
	[Enum.KeyCode.DPadUp] = "Up",
	[Enum.KeyCode.Down] = "Down",
	[Enum.KeyCode.S] = "Down",
	[Enum.KeyCode.DPadDown] = "Down",
	[Enum.KeyCode.Left] = "Left",
	[Enum.KeyCode.A] = "Left",
	[Enum.KeyCode.DPadLeft] = "Left",
	[Enum.KeyCode.Right] = "Right",
	[Enum.KeyCode.D] = "Right",
	[Enum.KeyCode.DPadRight] = "Right",
}
local ACTION_KEYS = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.Return] = true }
local CANCEL_KEYS = { [Enum.KeyCode.Escape] = true, [Enum.KeyCode.ButtonB] = true }

function Minigame.init(gui)
	local event = ReplicatedStorage:WaitForChild("Minigame")
	local player = Players.LocalPlayer

	local card = UITheme.card(gui, "Minigame", UDim2.fromOffset(380, 230))
	-- Fica na parte de baixo, entre o direcional e o botão de pulo, sem cobrir o painel do topo.
	card.AnchorPoint = Vector2.new(0.5, 1)
	card.Position = UDim2.new(0.5, 0, 1, -8)
	card.Visible = false
	local scale = Instance.new("UIScale")
	scale.Parent = card
	local fit = Instance.new("UISizeConstraint")
	fit.MaxSize = Vector2.new(420, 260)
	fit.Parent = card

	local title = UITheme.text(card, "Titulo", "", 24, UITheme.Fonts.Title, Colors.Title)
	title.Position = UDim2.new(0, 16, 0, 10)
	title.Size = UDim2.new(1, -64, 0, 30)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local hint = UITheme.text(card, "Dica", "", 15, UITheme.Fonts.Body, Colors.Muted)
	hint.Position = UDim2.new(0, 16, 0, 40)
	hint.Size = UDim2.new(1, -32, 0, 20)
	hint.TextXAlignment = Enum.TextXAlignment.Left
	local close = UITheme.button(card, "Cancelar", "X", Colors.Bad)
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -10, 0, 10)
	close.Size = UDim2.fromOffset(34, 34)

	-- Barra de tempo
	local timeBack = Instance.new("Frame")
	timeBack.Name = "Tempo"
	timeBack.AnchorPoint = Vector2.new(0.5, 1)
	timeBack.Position = UDim2.new(0.5, 0, 1, -12)
	timeBack.Size = UDim2.new(1, -32, 0, 8)
	timeBack.BackgroundColor3 = Color3.fromRGB(14, 22, 26)
	timeBack.BorderSizePixel = 0
	UITheme.corner(timeBack, 4)
	timeBack.Parent = card
	local timeFill = Instance.new("Frame")
	timeFill.Name = "Preenchimento"
	timeFill.Size = UDim2.fromScale(1, 1)
	timeFill.BackgroundColor3 = Colors.Accent
	timeFill.BorderSizePixel = 0
	UITheme.corner(timeFill, 4)
	timeFill.Parent = timeBack

	-- Área do desafio
	local area = Instance.new("Frame")
	area.Name = "Area"
	area.BackgroundTransparency = 1
	area.Position = UDim2.new(0, 16, 0, 66)
	area.Size = UDim2.new(1, -32, 1, -92)
	area.Parent = card

	local current = nil -- sessão ativa
	local connections = {}

	local function disconnectAll()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	local function hide()
		current = nil
		disconnectAll()
		area:ClearAllChildren()
		card.Visible = false
	end

	-- Em telas baixas (celular na horizontal) o painel encolhe para caber abaixo do HUD.
	local function baseScale()
		local size = gui.AbsoluteSize
		local portrait = size.X < size.Y
		-- Em retrato o painel sobe para não cobrir o direcional e o botão de pulo.
		card.Position = UDim2.new(0.5, 0, 1, if portrait then -150 else -8)
		local byHeight = (size.Y - (if portrait then 300 else 150)) / 240
		local byWidth = (size.X - 16) / 380
		return math.clamp(math.min(byHeight, byWidth), 0.6, 1)
	end
	local function show()
		card.Visible = true
		scale.Scale = baseScale() * 0.7
		UITheme.tween(scale, 0.25, { Scale = baseScale() }, Enum.EasingStyle.Back)
	end

	local function flash(color)
		local stroke = card:FindFirstChildOfClass("UIStroke")
		stroke.Color = color
		stroke.Transparency = 0
		UITheme.tween(stroke, 0.6, { Transparency = 0.7 })
		scale.Scale = baseScale() * 1.06
		UITheme.tween(scale, 0.25, { Scale = baseScale() }, Enum.EasingStyle.Back)
	end

	local function send(session, answer)
		if current ~= session or session.sent then
			return
		end
		session.sent = true
		event:FireServer(session.id, answer)
	end

	local function cancel()
		if current then
			local session = current
			session.sent = true
			event:FireServer("Cancelar")
			hide()
		end
	end
	close.Activated:Connect(cancel)

	local function startSequence(session, data)
		hint.Text = "Repita a sequência • setas, WASD ou toque"
		local tiles = {}
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 56)
		row.Parent = area
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = row
		for index, direction in data.Sequence do
			local tile = Instance.new("TextLabel")
			tile.Name = "Passo" .. index
			tile.Size = UDim2.fromOffset(52, 52)
			tile.BackgroundColor3 = Colors.BoardLight
			tile.Text = ARROWS[direction]
			tile.TextSize = 28
			tile.Font = UITheme.Fonts.Strong
			tile.TextColor3 = Colors.Chalk
			tile.LayoutOrder = index
			UITheme.corner(tile, 10)
			UITheme.stroke(tile, Colors.Chalk, 2, 0.8)
			tile.Parent = row
			tiles[index] = tile
		end
		session.entered = {}
		local function mark(index)
			for tileIndex, tile in tiles do
				local active = tileIndex == index
				UITheme.tween(tile, 0.1, {
					BackgroundColor3 = if tileIndex < index then Colors.Good elseif active then Colors.Accent else Colors.BoardLight,
					TextColor3 = if active then Colors.Board else Colors.Chalk,
				})
			end
		end
		mark(1)
		local function press(direction)
			if current ~= session or session.sent then
				return
			end
			local index = #session.entered + 1
			table.insert(session.entered, direction)
			card:SetAttribute("Entrou", table.concat(session.entered, ",") .. " | " .. table.concat(data.Sequence, ","))
			if direction ~= data.Sequence[index] then
				-- Erro local: avisa já; o servidor confirma pela resposta incompleta/errada.
				UITheme.tween(tiles[index], 0.1, { BackgroundColor3 = Colors.Bad })
				flash(Colors.Bad)
				send(session, session.entered)
				return
			end
			mark(index + 1)
			if index == #data.Sequence then
				send(session, session.entered)
			end
		end
		-- Botões de seta para toque e mouse.
		local pad = Instance.new("Frame")
		pad.BackgroundTransparency = 1
		pad.AnchorPoint = Vector2.new(0.5, 1)
		pad.Position = UDim2.fromScale(0.5, 1)
		pad.Size = UDim2.fromOffset(190, 64)
		pad.Parent = area
		local padLayout = Instance.new("UIListLayout")
		padLayout.FillDirection = Enum.FillDirection.Horizontal
		padLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		padLayout.Padding = UDim.new(0, 8)
		padLayout.SortOrder = Enum.SortOrder.LayoutOrder
		padLayout.Parent = pad
		for order, direction in { "Left", "Up", "Down", "Right" } do
			local arrow = UITheme.button(pad, "Seta" .. direction, ARROWS[direction], Colors.Info)
			arrow.LayoutOrder = order
			arrow.Size = UDim2.fromOffset(44, 56)
			arrow.Activated:Connect(function()
				press(direction)
			end)
		end
		table.insert(
			connections,
			UserInputService.InputBegan:Connect(function(input)
				local direction = KEYS[input.KeyCode]
				if direction then
					press(direction)
				end
			end)
		)
	end

	local function startTiming(session, data)
		hint.Text = "Aperte no verde • espaço, toque ou botão A"
		local track = Instance.new("Frame")
		track.Name = "Trilho"
		track.AnchorPoint = Vector2.new(0.5, 0)
		track.Position = UDim2.new(0.5, 0, 0, 8)
		track.Size = UDim2.new(1, 0, 0, 34)
		track.BackgroundColor3 = Color3.fromRGB(14, 22, 26)
		UITheme.corner(track, 17)
		UITheme.stroke(track, Colors.Chalk, 2, 0.8)
		track.Parent = area
		local zone = Instance.new("Frame")
		zone.Name = "Zona"
		zone.AnchorPoint = Vector2.new(0.5, 0.5)
		zone.Position = UDim2.fromScale(data.Center, 0.5)
		zone.Size = UDim2.fromScale(data.Width * 2, 1)
		zone.BackgroundColor3 = Colors.Good
		zone.BackgroundTransparency = 0.15
		UITheme.corner(zone, 17)
		zone.Parent = track
		local marker = Instance.new("Frame")
		marker.Name = "Marcador"
		marker.AnchorPoint = Vector2.new(0.5, 0.5)
		marker.Size = UDim2.fromOffset(8, 44)
		marker.BackgroundColor3 = Colors.Accent
		UITheme.corner(marker, 4)
		marker.Parent = track
		local go = UITheme.button(area, "Agora", "AGORA!", Colors.Accent)
		go.TextColor3 = Colors.Ink
		go.TextStrokeTransparency = 1
		go.AnchorPoint = Vector2.new(0.5, 1)
		go.Position = UDim2.fromScale(0.5, 1)
		go.Size = UDim2.fromOffset(180, 54)
		local startedAt = os.clock()
		local function press()
			if current ~= session or session.sent then
				return
			end
			send(session, os.clock() - startedAt)
		end
		go.Activated:Connect(press)
		table.insert(
			connections,
			UserInputService.InputBegan:Connect(function(input)
				if ACTION_KEYS[input.KeyCode] then
					press()
				end
			end)
		)
		table.insert(
			connections,
			RunService.RenderStepped:Connect(function()
				marker.Position = UDim2.fromScale(Rules.pingPong(os.clock() - startedAt, data.Period), 0.5)
			end)
		)
	end

	local function onActionKey(callback)
		table.insert(
			connections,
			UserInputService.InputBegan:Connect(function(input)
				if ACTION_KEYS[input.KeyCode] then
					callback()
				end
			end)
		)
	end

	local function actionButton(text)
		local button = UITheme.button(area, "Agora", text, Colors.Accent)
		button.TextColor3 = Colors.Ink
		button.TextStrokeTransparency = 1
		button.AnchorPoint = Vector2.new(0.5, 1)
		button.Position = UDim2.fromScale(0.5, 1)
		button.Size = UDim2.fromOffset(180, 54)
		return button
	end

	-- Trilho com faixa verde e marcador (usado por Mirar e Equilibrar).
	local function bar(name, y, zoneCenter, zoneHalf, height)
		local track = Instance.new("Frame")
		track.Name = name
		track.Position = UDim2.new(0, 0, 0, y)
		track.Size = UDim2.new(1, 0, 0, height)
		track.BackgroundColor3 = Color3.fromRGB(14, 22, 26)
		UITheme.corner(track, height / 2)
		track.Parent = area
		local zone = Instance.new("Frame")
		zone.Name = "Zona"
		zone.AnchorPoint = Vector2.new(0.5, 0.5)
		zone.Position = UDim2.fromScale(zoneCenter, 0.5)
		zone.Size = UDim2.fromScale(zoneHalf * 2, 1)
		zone.BackgroundColor3 = Colors.Good
		UITheme.corner(zone, height / 2)
		zone.Parent = track
		local marker = Instance.new("Frame")
		marker.Name = "Marcador"
		marker.AnchorPoint = Vector2.new(0.5, 0.5)
		marker.Position = UDim2.fromScale(0, 0.5)
		marker.Size = UDim2.fromOffset(8, height + 8)
		marker.BackgroundColor3 = Colors.Accent
		marker.ZIndex = 2
		UITheme.corner(marker, 4)
		marker.Parent = track
		return track, zone, marker
	end

	local function startAim(session, data)
		hint.Text = "1º trava a direção, 2º a força • espaço, toque ou botão A"
		local _, _, direction = bar("Direcao", 8, data.Direction, data.Width, 24)
		local _, _, power = bar("Forca", 44, data.Power, data.Width, 24)
		local go = actionButton("DIREÇÃO!")
		local startedAt = os.clock()
		local first = nil
		local function press()
			if current ~= session or session.sent then
				return
			end
			local now = os.clock() - startedAt
			if not first then
				first = now
				go.Text = "FORÇA!"
			elseif now - first >= 0.15 then
				send(session, { first, now })
			end
		end
		go.Activated:Connect(press)
		onActionKey(press)
		table.insert(
			connections,
			RunService.RenderStepped:Connect(function()
				local now = os.clock() - startedAt
				direction.Position = UDim2.fromScale(Rules.pingPong(first or now, data.Period), 0.5)
				power.Position = UDim2.fromScale(if first then Rules.pingPong(now - first, data.Period) else 0, 0.5)
			end)
		)
	end

	local function startMemory(session, data)
		hint.Text = "Decore a cola antes que ela suma!"
		local shown = UITheme.text(area, "Cola", "", 40, UITheme.Fonts.Strong, Colors.Ink)
		shown.Size = UDim2.new(1, 0, 0, 52)
		local symbols = {}
		for index, id in data.Sequence do
			symbols[index] = Rules.SYMBOLS[id]
		end
		shown.Text = table.concat(symbols, "  ")
		local pad = Instance.new("Frame")
		pad.BackgroundTransparency = 1
		pad.AnchorPoint = Vector2.new(0.5, 1)
		pad.Position = UDim2.fromScale(0.5, 1)
		pad.Size = UDim2.new(1, 0, 0, 60)
		pad.Visible = false
		pad.Parent = area
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Padding = UDim.new(0, 10)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = pad
		local entered = {}
		local function choose(id)
			if current ~= session or session.sent or not pad.Visible then
				return
			end
			table.insert(entered, id)
			shown.Text = shown.Text .. Rules.SYMBOLS[id] .. " "
			if id ~= data.Sequence[#entered] or #entered == #data.Sequence then
				send(session, entered)
			end
		end
		local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
		for id, symbol in Rules.SYMBOLS do
			local option = UITheme.button(pad, "Simbolo" .. id, `{symbol}  {id}`, Colors.Info)
			option.LayoutOrder = id
			option.Size = UDim2.fromOffset(70, 56)
			option.Activated:Connect(function()
				choose(id)
			end)
		end
		table.insert(
			connections,
			UserInputService.InputBegan:Connect(function(input)
				local id = table.find(keys, input.KeyCode)
				if id then
					choose(id)
				end
			end)
		)
		task.delay(data.ShowTime, function()
			if current == session and not session.sent then
				shown.Text = ""
				pad.Visible = true
				hint.Text = "Repita a ordem • toque ou teclas 1 a 4"
			end
		end)
	end

	local function startRhythm(session, data)
		hint.Text = "Aperte quando a nota chegar no círculo • espaço, toque ou A"
		local lane = Instance.new("Frame")
		lane.Position = UDim2.new(0, 0, 0, 14)
		lane.Size = UDim2.new(1, 0, 0, 44)
		lane.BackgroundColor3 = Color3.fromRGB(14, 22, 26)
		lane.ClipsDescendants = true
		UITheme.corner(lane, 12)
		lane.Parent = area
		local function dot(name, size, color)
			local circle = Instance.new("Frame")
			circle.Name = name
			circle.AnchorPoint = Vector2.new(0.5, 0.5)
			circle.Size = UDim2.fromOffset(size, size)
			circle.BackgroundColor3 = color
			UITheme.corner(circle, size / 2)
			circle.Parent = lane
			return circle
		end
		local target = dot("Alvo", 36, Colors.BoardLight)
		target.Position = UDim2.fromScale(0.15, 0.5)
		UITheme.stroke(target, Colors.Chalk, 3, 0.2)
		local notes = {}
		for index = 1, #data.Beats do
			notes[index] = dot("Nota" .. index, 24, Colors.Accent)
		end
		local go = actionButton("TOQUE!")
		local startedAt = os.clock()
		local presses = {}
		local function press()
			if current ~= session or session.sent then
				return
			end
			local now = os.clock() - startedAt
			table.insert(presses, now)
			local index = #presses
			local hit = math.abs(now - data.Beats[index]) <= data.Window
			notes[index].BackgroundColor3 = if hit then Colors.Good else Colors.Bad
			if not hit or index == #data.Beats then
				send(session, presses)
			end
		end
		go.Activated:Connect(press)
		onActionKey(press)
		table.insert(
			connections,
			RunService.RenderStepped:Connect(function()
				local now = os.clock() - startedAt
				for index, note in notes do
					note.Position = UDim2.fromScale(0.15 + (data.Beats[index] - now) * 0.45, 0.5)
				end
			end)
		)
	end

	local function startBalance(session, data)
		hint.Text = "Segure para subir, solte para descer • fique no verde"
		local _, zone, marker = bar("Equilibrio", 14, Rules.zoneCenter(data, 0), data.Half, 40)
		local go = actionButton("SEGURE")
		local wantHold, holding = false, false
		local function set(value)
			wantHold = value
		end
		go.MouseButton1Down:Connect(function()
			set(true)
		end)
		go.MouseButton1Up:Connect(function()
			set(false)
		end)
		go.MouseLeave:Connect(function()
			set(false)
		end)
		for _, spec in { { "InputBegan", true }, { "InputEnded", false } } do
			table.insert(
				connections,
				UserInputService[spec[1]]:Connect(function(input)
					if ACTION_KEYS[input.KeyCode] then
						set(spec[2])
					end
				end)
			)
		end
		local startedAt = os.clock()
		local steps = Rules.balanceSteps(data)
		local step, y, v, inside = 0, 0.5, 0, 0
		local toggles = {}
		table.insert(
			connections,
			RunService.RenderStepped:Connect(function()
				-- Passos fixos: o servidor repete exatamente a mesma simulação.
				local target = math.min(math.floor((os.clock() - startedAt) / Rules.STEP), steps)
				while step < target do
					step += 1
					if wantHold ~= holding then
						holding = wantHold
						table.insert(toggles, step)
					end
					y, v = Rules.balanceStep(y, v, holding)
					if math.abs(y - Rules.zoneCenter(data, step * Rules.STEP)) <= data.Half then
						inside += 1
					end
				end
				marker.Position = UDim2.fromScale(y, 0.5)
				zone.Position = UDim2.fromScale(Rules.zoneCenter(data, step * Rules.STEP), 0.5)
				hint.Text = `No verde: {math.floor(inside / steps * 100)}% de {math.floor(data.Need * 100)}%`
				if step >= steps then
					send(session, toggles)
				end
			end)
		)
	end

	event.OnClientEvent:Connect(function(kind, id, second, data)
		-- "Iniciar": second = tipo, data = desafio. "Resultado": second = acertou, data = segundos que faltam.
		if kind == "Iniciar" then
			if current then
				hide()
			end
			local session = { id = id, kind = second, startedAt = os.clock(), sent = false }
			current = session
			title.Text = data.Title
			timeFill.Size = UDim2.fromScale(1, 1)
			timeFill.BackgroundColor3 = Colors.Accent
			area:ClearAllChildren()
			local starters = {
				Sequencia = startSequence,
				Momento = startTiming,
				Mirar = startAim,
				Memoria = startMemory,
				Ritmo = startRhythm,
				Equilibrio = startBalance,
			}
			starters[second](session, data)
			table.insert(
				connections,
				UserInputService.InputBegan:Connect(function(input)
					if CANCEL_KEYS[input.KeyCode] then
						cancel()
					end
				end)
			)
			table.insert(
				connections,
				RunService.RenderStepped:Connect(function()
					local left = 1 - (os.clock() - session.startedAt) / data.MaxTime
					timeFill.Size = UDim2.fromScale(math.clamp(left, 0, 1), 1)
					timeFill.BackgroundColor3 = if left < 0.3 then Colors.Bad else Colors.Accent
				end)
			)
			show()
		elseif kind == "Resultado" and current and current.id == id then
			local session = current
			session.resolved = true
			disconnectAll()
			flash(if second then Colors.Good else Colors.Bad)
			local remaining = if type(data) == "number" then math.ceil(data) else 0
			hint.Text = if not second
				then "Errou! A turma ouviu o barulho."
				elseif remaining > 0 then `Acertou! Fique perto por mais {remaining} s.`
				else "Boa! Tarefa concluída."
			hint.TextColor3 = if second then Colors.GoodText else Colors.BadText
			task.delay(if second and remaining > 0 then 1.6 else 0.8, function()
				if current == session then
					hint.TextColor3 = Colors.Muted
					hide()
				end
			end)
		end
	end)

	-- A tarefa acabou no servidor (flagrado, longe demais, tempo): fecha o painel.
	player:GetAttributeChangedSignal("FazendoTarefa"):Connect(function()
		local session = current
		if session and not player:GetAttribute("FazendoTarefa") then
			task.delay(0.35, function()
				if current == session and not session.resolved then
					hide()
				end
			end)
		end
	end)
	return { isOpen = function() return current ~= nil end }
end

return Minigame
