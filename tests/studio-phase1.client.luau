-- LocalScript temporário usado pelo teste de tarefa do StudioTestService.
local replicated = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
repeat
	task.wait(0.1)
until replicated:GetAttribute("TestTaskReady")
	or replicated:GetAttribute("TestLeaveUserId")
	or replicated:GetAttribute("TestBoardReady")
	or replicated:GetAttribute("TestClickUserId")
	or replicated:GetAttribute("TestHudReady")
	or replicated:GetAttribute("TestMarathonRound")
	or replicated:GetAttribute("TestPhase2Mode")
	or replicated:GetAttribute("TestEntrance")
	or replicated:GetAttribute("TestVoteUI")
	or replicated:GetAttribute("TestHideReady")
	or replicated:GetAttribute("TestShopUI")
if replicated:GetAttribute("TestShopUI") then
	local report = replicated:WaitForChild("TestShopResponse")
	local ok, err = pcall(function()
		local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsProgresso", 10)
		local shop = gui:WaitForChild("Loja")
		local list = shop:WaitForChild("Itens")
		local catalog = require(replicated.Shared.CosmeticDefinitions)
		local starterGui = game:GetService("StarterGui")
		starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
		starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		task.wait(0.6)
		local input = game:GetService("UserInputService"):CreateVirtualInput()
		local inset = game:GetService("GuiService"):GetGuiInset()
		local function click(button, opens)
			for _ = 1, 6 do
				if shop.Visible == opens then
					return
				end
				local pos = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
				input:SendMousePosition(pos)
				task.wait(0.2)
				input:SendMouseButton(pos, Enum.UserInputType.MouseButton1, true)
				task.wait(0.1)
				input:SendMouseButton(pos, Enum.UserInputType.MouseButton1, false)
				task.wait(0.4)
			end
			assert(shop.Visible == opens, "Clique sem resposta em " .. button.Name)
		end
		assert(not shop.Visible and not list.BoneEscolar.Previa.CurrentCamera, "Prévias carregadas antes de abrir")
		click(gui.AbrirLoja, true)
		assert(gui.FundoLoja.Visible, "O fundo da loja não abriu")
		local previews = {}
		local meshes, assetsLoaded = {}, {}
		for _, item in catalog.Items do
			if item.Emote then
				continue
			end
			local preview = list[item.Id].Previa
			local model = preview:FindFirstChildOfClass("Model")
			assert(preview.CurrentCamera and model and model:GetAttribute("Cosmetico") == item.Id, "Prévia incorreta: " .. item.Id)
			assert(#model:GetChildren() == #item.Pieces, "Peças ausentes: " .. item.Id)
			for index, spec in item.Pieces do
				local part = model["Peca" .. index]
				assert(part.Color == spec.Color and part.Size == spec.Size and part.Anchored and not part.CanCollide, part.Name)
				if spec.Mesh then
					local template = replicated.Shared.CosmeticMeshes[spec.Mesh.Template]
					assert(part:IsA("MeshPart") and part.MeshId == template.MeshId and part.TextureID == (spec.Mesh.TextureId or ""), "Malha da prévia incorreta: " .. item.Id)
					table.insert(meshes, part)
					assetsLoaded[part.MeshId] = false
					if part.TextureID ~= "" then
						assetsLoaded[part.TextureID] = false
					end
				end
			end
			previews[item.Id] = model
		end
		game:GetService("ContentProvider"):PreloadAsync(meshes, function(asset, status)
			assetsLoaded[asset] = status == Enum.AssetFetchStatus.Success
		end)
		for asset, loaded in assetsLoaded do
			assert(loaded, "Asset da prévia não carregou: " .. asset)
		end
		click(shop.Fechar, false)
		assert(not gui.FundoLoja.Visible, "O fundo continuou visível depois de fechar")
		click(gui.AbrirLoja, true)
		for id, model in previews do
			assert(model.Parent == list[id].Previa, "Prévia recriada: " .. id)
		end
	end)
	report:FireServer(if ok then "PASS" else tostring(err))
	return
end
if replicated:GetAttribute("TestGymUI") and player:GetAttribute("Role") == "Professor" then
	local response = replicated:WaitForChild("TestPhase2Response")
	local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD")
	local catch = gui:WaitForChild("Flagrar")
	local sprint = gui:WaitForChild("Habilidade3")
	local deadline = os.clock() + 15
	repeat
		task.wait(0.1)
	until (not catch.Visible and sprint.Visible and sprint.Text:find("Correr na quadra", 1, true))
		or os.clock() > deadline
	response:FireServer(not catch.Visible and sprint.Visible and sprint.Text:find("Correr na quadra", 1, true) ~= nil)
	return
end
if replicated:GetAttribute("TestLeaveUserId") == player.UserId then
	game:GetService("StudioTestService"):LeaveTest()
	return
end
if replicated:GetAttribute("TestHideReady") then
	if player:GetAttribute("Role") ~= "Aluno" then
		return
	end
	local seat = nil
	repeat
		task.wait(0.1)
		local map = workspace:FindFirstChild("MapaAtivo")
		local desks = map and map:FindFirstChild("Carteiras")
		seat = desks and desks:GetChildren()[1] and desks:GetChildren()[1]:FindFirstChild("Assento", true)
	until seat
	local prompt = seat:WaitForChild("EsconderSe")
	local lastTrigger, lastExit = 0, 0
	while true do
		local trigger = replicated:GetAttribute("TestHideTrigger") or 0
		if trigger > lastTrigger then
			lastTrigger = trigger
			prompt:InputHoldBegin()
			task.wait(0.1)
			prompt:InputHoldEnd()
		end
		local exit = replicated:GetAttribute("TestHideExit") or 0
		if exit > lastExit then
			lastExit = exit
			replicated:WaitForChild("HideExit"):FireServer()
		end
		task.wait(0.1)
	end
end
if replicated:GetAttribute("TestVoteUI") then
	local response = replicated:WaitForChild("TestPhase2Response")
	local ok, err = pcall(function()
		local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD")
		local deadline = os.clock() + 40
		repeat
			task.wait(0.1)
		until gui.Votacao.Visible or os.clock() > deadline
		assert(gui.Votacao.Visible, "Votação não apareceu")
		task.wait(0.3)
		local buttons = 0
		for _, child in gui.Votacao:GetChildren() do
			if child:IsA("TextButton") then
				buttons += 1
			end
		end
		assert(buttons == 5, "Botões de voto: " .. buttons)
		local input = game:GetService("UserInputService"):CreateVirtualInput()
		local inset = game:GetService("GuiService"):GetGuiInset()
		local choice = gui.Votacao:FindFirstChild("Voto_Refeitorio")
		assert(choice, "Botão do refeitório ausente")
		for _ = 1, 6 do
			assert(choice.Parent == gui.Votacao, "Botão foi recriado durante a votação")
			local position = choice.AbsolutePosition + choice.AbsoluteSize / 2 + inset
			input:SendMousePosition(position)
			task.wait(0.4)
			input:SendMouseButton(position, Enum.UserInputType.MouseButton1, true)
			task.wait(0.1)
			input:SendMouseButton(position, Enum.UserInputType.MouseButton1, false)
			task.wait(0.5)
			if player:GetAttribute("Voto") == "Refeitorio" then
				break
			end
		end
		assert(player:GetAttribute("Voto") == "Refeitorio", "Clique não registrou o voto")
		assert(choice.Parent == gui.Votacao, "Botão foi recriado ao registrar o voto")
	end)
	response:FireServer(if ok then "PASS" else tostring(err))
	return
end
if replicated:GetAttribute("TestEntrance") then
	local response = replicated:WaitForChild("TestPhase2Response")
	local ok, err = pcall(function()
		local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD")
		local deadline = os.clock() + 40
		repeat
			task.wait(0.1)
		until (replicated:GetAttribute("Cutscene") == "Entrada" and player:GetAttribute("Role") ~= "Espectador")
			or os.clock() > deadline
		task.wait(1)
		assert(replicated:GetAttribute("Cutscene") == "Entrada", "Cena não começou")
		assert(workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable, "Câmera da cena")
		assert(gui.Cena.Visible, "Aviso da cena")
		deadline = os.clock() + 10
		repeat
			task.wait(0.1)
		until replicated:GetAttribute("Cutscene") == nil or os.clock() > deadline
		task.wait(0.5)
		assert(workspace.CurrentCamera.CameraType == Enum.CameraType.Custom, "Câmera não voltou")
		assert(not gui.Cena.Visible, "Aviso da cena não sumiu")
	end)
	response:FireServer(if ok then "PASS" else tostring(err))
	return
end
if replicated:GetAttribute("TestPhase2Mode") then
	if player:GetAttribute("Role") ~= "Aluno" then
		return
	end
	local response = replicated:WaitForChild("TestPhase2Response")
	local ok, err = pcall(function()
		local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD")
		if replicated:GetAttribute("TestPhase2Mode") == "WorstStudents:warning" then
			local alert = gui:WaitForChild("AlertaProfessor")
			local deadline = os.clock() + 6
			repeat
				task.wait(0.1)
			until alert.Visible or os.clock() > deadline
			assert(alert.Visible, "Aviso não apareceu")
			response:FireServer("SEEN")
			deadline = os.clock() + 6
			repeat
				task.wait(0.1)
			until not alert.Visible or os.clock() > deadline
			assert(not alert.Visible, "Aviso não desapareceu")
		elseif replicated:GetAttribute("TestPhase2Mode") == "WorstStudents:spectate" then
			local deadline = os.clock() + 4
			repeat
				task.wait(0.1)
			until gui.Assistir.Visible or os.clock() > deadline
			assert(gui.Assistir.Visible, "Botão Assistir não apareceu")
			local input = game:GetService("UserInputService"):CreateVirtualInput()
			local inset = game:GetService("GuiService"):GetGuiInset()
			local own = player.Character:FindFirstChildOfClass("Humanoid")
			for _ = 1, 3 do
				local position = gui.Assistir.AbsolutePosition + gui.Assistir.AbsoluteSize / 2 + inset
				input:SendMousePosition(position)
				task.wait(0.5)
				input:SendMouseButton(position, Enum.UserInputType.MouseButton1, true)
				task.wait(0.1)
				input:SendMouseButton(position, Enum.UserInputType.MouseButton1, false)
				task.wait(0.4)
				if workspace.CurrentCamera.CameraSubject ~= own then
					break
				end
			end
			assert(workspace.CurrentCamera.CameraSubject ~= own, "Câmera não trocou para outro participante")
		elseif replicated:GetAttribute("TestPhase2Mode") == "WorstStudents:abilityui" then
			local deadline = os.clock() + 4
			repeat
				task.wait(0.1)
			until gui.Habilidade1.Visible or os.clock() > deadline
			assert(gui.Habilidade1.Visible, "Botão de habilidade não apareceu")
			assert(string.find(gui.Habilidade1.Text, "Distração", 1, true), "Nome da habilidade")
			local input = game:GetService("UserInputService"):CreateVirtualInput()
			local inset = game:GetService("GuiService"):GetGuiInset()
			for _ = 1, 3 do
				local position = gui.Habilidade1.AbsolutePosition + gui.Habilidade1.AbsoluteSize / 2 + inset
				input:SendMousePosition(position)
				task.wait(0.5)
				input:SendMouseButton(position, Enum.UserInputType.MouseButton1, true)
				task.wait(0.1)
				input:SendMouseButton(position, Enum.UserInputType.MouseButton1, false)
				task.wait(0.6)
				if player:GetAttribute("Cd_Distracao") then
					break
				end
			end
			assert(player:GetAttribute("Cd_Distracao"), "Clique não usou a habilidade")
			task.wait(0.4)
			assert(string.find(gui.Habilidade1.Text, "s)", 1, true), "Recarga não aparece no botão")
		elseif replicated:GetAttribute("TestPhase2Mode") == "WorstStudents:media" then
			local soundService = game:GetService("SoundService")
			local missing = {}
			for _, name in { "Bell", "Paper", "Success", "Caught" } do
				local source = soundService:WaitForChild("WorstStudents" .. name)
				local deadline = os.clock() + 2
				repeat
					task.wait(0.1)
				until source.IsReady or os.clock() > deadline
				if not source.IsReady then
					table.insert(missing, name)
				end
			end
			assert(#missing == 0, "Áudios não carregaram: " .. table.concat(missing, ", "))
		else
			local input = game:GetService("UserInputService"):CreateVirtualInput()
			local function click(button)
				local inset = game:GetService("GuiService"):GetGuiInset()
				local pos = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
				input:SendMousePosition(pos)
				task.wait(0.5)
				input:SendMouseButton(pos, Enum.UserInputType.MouseButton1, true)
				task.wait(0.1)
				input:SendMouseButton(pos, Enum.UserInputType.MouseButton1, false)
				task.wait(0.3)
			end
			-- O clique virtual pode se perder sob carga; repete só enquanto o menu está fechado.
			for _ = 1, 3 do
				click(gui.Configuracoes)
				if gui.Volume.Visible then
					break
				end
			end
			assert(gui.Volume.Visible and gui.Dicas.Visible, "Menu não abriu")
			click(gui.Volume)
			assert(gui.Volume.Text == "Volume: 50%", "Volume não alterou")
			assert(
				game:GetService("SoundService").WorstStudentsBell.Volume == 0.5,
				"Volume do áudio não alterou"
			)
			click(gui.Dicas)
			assert(not gui.Painel.Instrucoes.Visible, "Dicas não foram ocultadas")
		end
	end)
	response:FireServer(if ok then "PASS" else tostring(err))
	return
end
if replicated:GetAttribute("TestMarathonRound") then
	local lastRound = 0
	while lastRound < 5 do
		local round = replicated:GetAttribute("TestMarathonRound") or 0
		if round > lastRound then
			lastRound = round
			task.wait(0.5)
			if player:GetAttribute("Role") == "Aluno" then
				local prompt = workspace:WaitForChild("MapaAtivo"):FindFirstChild("TarefaBolinha", true)
				task.wait(1)
				prompt:InputHoldBegin()
				task.wait(4)
				prompt:InputHoldEnd()
			end
		end
		task.wait(0.1)
	end
	return
end
if replicated:GetAttribute("TestHudReady") then
	local event = replicated:WaitForChild("TestHudResponse")
	local panel = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD"):WaitForChild("Painel")
	task.wait(0.3)
	event:FireServer("Playing", panel.Estado.Text, panel.Papel.Text, panel.Relogio.Visible and panel.Relogio.Text)
	repeat
		task.wait(0.1)
	until replicated:GetAttribute("RoundState") == "Ending"
	task.wait(0.3)
	event:FireServer("Ending", panel.Estado.Text, panel.Papel.Text, panel.Relogio.Visible and panel.Relogio.Text)
	return
end
if replicated:GetAttribute("TestClickUserId") and player:GetAttribute("Role") == "Professor" then
	local ok, err = pcall(function()
		local target = game:GetService("Players")
			:GetPlayerByUserId(replicated:GetAttribute("TestClickUserId"))
		local root = target.Character:WaitForChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 8, -70), root.Position)
		task.wait(1)
		local screen = camera:WorldToScreenPoint(root.Position)
		local input = game:GetService("UserInputService"):CreateVirtualInput()
		local position = Vector2.new(screen.X, screen.Y)
		if replicated:GetAttribute("TestClickMode") == "button" then
			local button = player.PlayerGui.WorstStudentsHUD.Flagrar
			local inset = game:GetService("GuiService"):GetGuiInset()
			position = button.AbsolutePosition + button.AbsoluteSize / 2 + inset
		end
		input:SendMousePosition(position)
		task.wait(0.5)
		local hit = player:GetMouse().Target
		replicated:WaitForChild("TestClickResponse"):FireServer(
			"INFO: alvo=" .. tostring(hit and hit:GetFullName()) .. ", posição=" .. tostring(position)
		)
		input:SendMouseButton(position, Enum.UserInputType.MouseButton1, true)
		input:SendMouseButton(position, Enum.UserInputType.MouseButton1, false)
	end)
	if not ok then
		replicated:WaitForChild("TestClickResponse"):FireServer(tostring(err))
	end
	return
end
if replicated:GetAttribute("TestBoardReady") and player:GetAttribute("Role") == "Professor" then
	local prompt = workspace:WaitForChild("MapaAtivo"):FindFirstChild("EscreverNoQuadro", true)
	task.wait(1)
	prompt:InputHoldBegin()
	task.wait(4)
	prompt:InputHoldEnd()
	return
end
if player:GetAttribute("Role") == "Aluno" then
	local map = workspace:WaitForChild("MapaAtivo")
	local name = replicated:GetAttribute("TestTaskName") or "TarefaBolinha"
	local gym = replicated:GetAttribute("TestGymUI")
	local collection = game:GetService("CollectionService")
	local deadline = os.clock() + 8
	local prompt
	repeat
		prompt = if gym then collection:GetTagged("WorstStudentsGymTestTask")[1] else map:FindFirstChild(name, true)
		if not prompt then
			task.wait(0.1)
		end
	until prompt or os.clock() > deadline
	assert(prompt, "Interação de tarefa não replicou: " .. name)
	task.wait(1)
	local mode = replicated:GetAttribute("TestMinigameMode")
	if prompt.HoldDuration > 0 then
		prompt:InputHoldBegin()
		task.wait(prompt.HoldDuration + 1)
		prompt:InputHoldEnd()
	else
		-- Minigame: abre o desafio, responde conforme o modo e, se falhar de propósito, tenta de novo.
		local event = replicated:WaitForChild("Minigame")
		local gui = player:WaitForChild("PlayerGui"):WaitForChild("WorstStudentsHUD")
		local function attempt(how)
			local session
			local connection = event.OnClientEvent:Connect(function(kind, id, minigameKind, data)
				if kind == "Iniciar" then
					session = { id = id, kind = minigameKind, data = data, at = os.clock() }
				end
			end)
			prompt:InputHoldBegin()
			task.wait(0.1)
			prompt:InputHoldEnd()
			local deadline = os.clock() + 8
			repeat
				task.wait(0.05)
			until session or os.clock() > deadline
			connection:Disconnect()
			assert(session, "Minigame não iniciou")
			if how == "ui" then
				assert(gui.Minigame.Visible, "Painel do minigame não apareceu")
				local input = game:GetService("UserInputService"):CreateVirtualInput()
				local inset = game:GetService("GuiService"):GetGuiInset()
				task.wait(0.5)
				for index, direction in session.data.Sequence do
					local arrow = gui.Minigame:FindFirstChild("Seta" .. direction, true)
					local tile = gui.Minigame:FindFirstChild("Passo" .. index, true)
					assert(arrow and tile, "sem seta no passo " .. index .. " visivel=" .. tostring(gui.Minigame.Visible) .. " hint=" .. gui.Minigame.Dica.Text .. " entrou=" .. tostring(gui.Minigame:GetAttribute("Entrou")))
					for _ = 1, 5 do
						local position = arrow.AbsolutePosition + arrow.AbsoluteSize / 2 + inset
						input:SendMousePosition(position)
						task.wait(0.3)
						input:SendMouseButton(position, Enum.UserInputType.MouseButton1, true)
						task.wait(0.1)
						input:SendMouseButton(position, Enum.UserInputType.MouseButton1, false)
						task.wait(0.4)
						local entered = string.split(tostring(gui.Minigame:GetAttribute("Entrou")), " | ")[1]
						if #string.split(entered, ",") >= index or not gui.Minigame.Visible then
							break
						end
					end
				end
				local closeAt = os.clock() + 4
				repeat
					task.wait(0.1)
				until not gui.Minigame.Visible or os.clock() > closeAt
				assert(not gui.Minigame.Visible, "Painel não fechou depois do resultado")
				return
			end
			local data = session.data
			if session.kind == "Sequencia" then
				local answer = table.clone(data.Sequence)
				if how == "wrong" then
					answer[1] = if answer[1] == "Up" then "Down" else "Up"
				end
				if how ~= "fast" then
					task.wait(0.25 * #answer + 0.3)
				end
				event:FireServer(session.id, answer)
			elseif session.kind ~= "Momento" then
				local Rules = require(replicated.Shared.MinigameRules)
				local function waitAt(seconds)
					while os.clock() - session.at < seconds do
						task.wait()
					end
				end
				if session.kind == "Memoria" then
					waitAt(data.ShowTime + 0.15 * #data.Sequence + 0.3)
					event:FireServer(session.id, data.Sequence)
				elseif session.kind == "Mirar" then
					local first = data.Direction / 2 * data.Period
					local second = first + data.Period + data.Power / 2 * data.Period
					waitAt(second)
					event:FireServer(session.id, { first, second })
				elseif session.kind == "Ritmo" then
					waitAt(data.Beats[#data.Beats])
					event:FireServer(session.id, data.Beats)
				else
					local toggles, holding, y, v = {}, false, 0.5, 0
					for step = 1, Rules.balanceSteps(data) do
						if step % 6 == 1 then
							local want = y + v * 0.15 < Rules.zoneCenter(data, (step + 8) * Rules.STEP)
							if want ~= holding then
								table.insert(toggles, step)
								holding = want
							end
						end
						y, v = Rules.balanceStep(y, v, holding)
					end
					-- Antes do fim: a interface envia a própria resposta quando o tempo acaba.
					waitAt(data.Duration - 0.05)
					event:FireServer(session.id, toggles)
				end
			else
				local center = if how == "wrong" then (data.Center + 0.4) % 1 else data.Center
				local t = center / 2 * data.Period
				while t < 0.4 do
					t += data.Period
				end
				while os.clock() - session.at < t do
					task.wait()
				end
				event:FireServer(session.id, t)
			end
			task.wait(1.2)
		end
		local ok, err = pcall(function()
			if mode == "wrong" or mode == "fast" then
				attempt(mode)
				task.wait(1)
				attempt("correct")
			else
				attempt(mode or "correct")
			end
		end)
		if not ok then
			replicated:WaitForChild("TestMinigameDbg"):FireServer(tostring(err))
		end
	end
end
