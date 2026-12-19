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
if replicated:GetAttribute("TestLeaveUserId") == player.UserId then
	game:GetService("StudioTestService"):LeaveTest()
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
	event:FireServer("Playing", panel.Estado.Text, panel.Papel.Text)
	repeat
		task.wait(0.1)
	until replicated:GetAttribute("RoundState") == "Ending"
	task.wait(0.3)
	event:FireServer("Ending", panel.Estado.Text, panel.Papel.Text)
	return
end
if replicated:GetAttribute("TestClickUserId") and player:GetAttribute("Role") == "Professor" then
	local ok, err = pcall(function()
		local target = game:GetService("Players")
			:GetPlayerByUserId(replicated:GetAttribute("TestClickUserId"))
		local root = target.Character:WaitForChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 8, 40), root.Position)
		task.wait(1)
		local screen = camera:WorldToScreenPoint(root.Position)
		local input = game:GetService("UserInputService"):CreateVirtualInput()
		local position = Vector2.new(screen.X, screen.Y)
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
	local prompt = workspace:WaitForChild("MapaAtivo"):FindFirstChild("TarefaBolinha", true)
	task.wait(1)
	prompt:InputHoldBegin()
	task.wait(4)
	prompt:InputHoldEnd()
end
