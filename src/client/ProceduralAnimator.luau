--!nonstrict
-- Animações feitas por código (M4): o cliente move as juntas R15 conforme os atributos que o
-- servidor já replica. Sem assets publicados, então não há erro de permissão, e vale para bots.
-- Funciona com Motor6D e AnimationConstraint: as duas têm Transform.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local TaskDefinitions = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TaskDefinitions"))

local ProceduralAnimator = {}

local animByTask = {}
for _, definition in TaskDefinitions do
	animByTask[definition.Name] = definition.Anim
end

local function r(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

-- Cada pose: t (segundos) -> { junta = CFrame }. Ombro: X levanta à frente, Z abre para o lado
-- (positivo no direito, negativo no esquerdo). Cintura e pescoço: X negativo inclina para a frente.
local function wave(t, speed)
	return math.sin(t * speed)
end

local POSES = {
	Arremessar = function(t)
		local swing = wave(t, 6)
		return {
			RightShoulder = r(115 + swing * 55, 0, 10),
			RightElbow = r(55 - swing * 45),
			LeftShoulder = r(20, 0, -12),
			Waist = r(0, swing * 16),
		}
	end,
	Escrever = function(t)
		return {
			RightShoulder = r(55 + wave(t, 11) * 5, -14 + wave(t, 7) * 10),
			RightElbow = r(50),
			LeftShoulder = r(40, 16),
			LeftElbow = r(45),
			Neck = r(-24),
			Waist = r(-14),
		}
	end,
	Misturar = function(t)
		return {
			RightShoulder = r(62 + wave(t, 7) * 14, math.cos(t * 7) * 20),
			RightElbow = r(34),
			LeftShoulder = r(48, 14),
			LeftElbow = r(24),
			Waist = r(-12),
			Neck = r(-14),
		}
	end,
	Chutar = function(t)
		local swing = wave(t, 7)
		return {
			RightHip = r(12 + swing * 55),
			RightKnee = r(-35 + swing * 30),
			LeftShoulder = r(30 * swing, 0, -30),
			RightShoulder = r(-30 * swing, 0, 30),
			Waist = r(6),
		}
	end,
	Empurrar = function(t)
		local push = (wave(t, 6) + 1) / 2
		return {
			RightShoulder = r(72 + push * 22),
			LeftShoulder = r(72 + push * 22),
			RightElbow = r(60 - push * 55),
			LeftElbow = r(60 - push * 55),
			Waist = r(-8 - push * 14),
		}
	end,
	Pegar = function(t)
		local look = wave(t, 2.4)
		return {
			RightShoulder = r(58 + wave(t, 5) * 12),
			RightElbow = r(20),
			Waist = r(-24),
			Neck = r(10, look * 55), -- olha para os lados enquanto pega escondido
		}
	end,
	EscreverQuadro = function(t)
		return {
			RightShoulder = r(122 + wave(t, 9) * 7, wave(t, 3) * 28),
			RightElbow = r(26),
			Neck = r(6 + wave(t, 1.3) * 4),
		}
	end,
	Vigiar = function(t)
		return {
			RightShoulder = r(108, -34),
			RightElbow = r(112),
			Neck = r(0, wave(t, 2) * 45),
			Waist = r(0, wave(t, 2) * 18),
		}
	end,
	Escondido = function()
		return {
			RightHip = r(78),
			LeftHip = r(78),
			RightKnee = r(-108),
			LeftKnee = r(-108),
			Waist = r(-32),
			Neck = r(14),
			RightShoulder = r(48),
			LeftShoulder = r(48),
		}
	end,
	Triste = function(t)
		return {
			Neck = r(-34, wave(t, 1.6) * 10),
			Waist = r(-16),
			RightShoulder = r(6, 0, -4),
			LeftShoulder = r(6, 0, 4),
		}
	end,
	Comemorar = function(t)
		local hop = math.abs(wave(t, 5))
		return {
			RightShoulder = r(150 + hop * 20, 0, 22),
			LeftShoulder = r(150 + hop * 20, 0, -22),
			RightElbow = r(18 + hop * 25),
			LeftElbow = r(18 + hop * 25),
			Neck = r(14),
			Waist = r(4, wave(t, 2.5) * 12),
		}
	end,
	-- Gestos curtos (atributo Gesto)
	Chamar = function(t)
		return {
			RightShoulder = r(150, 0, 14),
			LeftShoulder = r(10, 0, -55),
			LeftElbow = r(100),
			Waist = r(8),
			Neck = r(6 + wave(t, 22) * 5),
		}
	end,
	Inspecionar = function(t)
		return {
			Waist = r(-34),
			Neck = r(-10, wave(t, 8) * 22),
			RightShoulder = r(70 + wave(t, 9) * 10),
			LeftShoulder = r(62 - wave(t, 9) * 10),
		}
	end,
	Virar = function()
		return { RightShoulder = r(0, 0, 70), LeftShoulder = r(0, 0, -70), Waist = r(0, 28), Neck = r(0, 24) }
	end,
	Flagrar = function(t)
		return {
			RightShoulder = r(96 + wave(t, 20) * 4, -6),
			LeftShoulder = r(8, 0, -46),
			LeftElbow = r(95),
			Waist = r(-10),
		}
	end,
	Pego = function(t)
		return {
			RightShoulder = r(134, 0, 40),
			LeftShoulder = r(134, 0, -40),
			RightElbow = r(70),
			LeftElbow = r(70),
			Neck = r(-12, wave(t, 16) * 18),
			Waist = r(14),
		}
	end,
	Distrair = function()
		return { RightShoulder = r(165, 0, -10), RightElbow = r(10), Waist = r(0, -20), Neck = r(0, -18) }
	end,
	Passar = function()
		return { RightShoulder = r(62, -40), RightElbow = r(12), Waist = r(0, -18), Neck = r(-6, 28) }
	end,
}

local GESTURE_TIME = { Chamar = 1.3, Inspecionar = 1.4, Virar = 0.6, Flagrar = 1, Pego = 1.4, Distrair = 0.7, Passar = 0.7 }
local JOINTS = {
	Neck = true,
	Waist = true,
	RightShoulder = true,
	LeftShoulder = true,
	RightElbow = true,
	LeftElbow = true,
	RightHip = true,
	LeftHip = true,
	RightKnee = true,
	LeftKnee = true,
}

local states = {} -- [character] = { joints, pose, weight, gesture, gestureAt }

local function jointsOf(character)
	local joints, count = {}, 0
	for _, instance in character:GetDescendants() do
		if JOINTS[instance.Name] and (instance:IsA("Motor6D") or instance:IsA("AnimationConstraint")) then
			joints[instance.Name] = instance
			count += 1
		end
	end
	return joints, count
end

local function choosePose(holder, state, now)
	local gesture = holder:GetAttribute("Gesto")
	if gesture ~= state.gesture then
		state.gesture = gesture
		state.gestureName = gesture and string.match(gesture, "^(%a+)")
		state.gestureAt = now
	end
	if state.gestureName and now - state.gestureAt < (GESTURE_TIME[state.gestureName] or 0) then
		return state.gestureName
	end
	local round = ReplicatedStorage:GetAttribute("RoundState")
	if round == "Ending" then
		local role = holder:GetAttribute("PapelFinal") -- o papel da partida já foi limpo
		local winner = ReplicatedStorage:GetAttribute("RoundWinner")
		if (winner == "Students" and role == "Aluno") or (winner == "Teacher" and role == "Professor") then
			return "Comemorar"
		elseif (winner == "Students" or winner == "Teacher") and (role == "Aluno" or role == "Professor") then
			return "Triste"
		end
		return nil
	end
	if holder:GetAttribute("Escondido") then
		return "Escondido"
	elseif holder:GetAttribute("Eliminado") then
		return "Triste"
	elseif holder:GetAttribute("DeCostas") then
		return "EscreverQuadro"
	elseif holder:GetAttribute("FazendoTarefa") then
		return animByTask[holder:GetAttribute("TarefaAtual")] or "Escrever"
	elseif holder:GetAttribute("Vigiando") then
		return "Vigiar"
	end
	return nil
end

local function animate(holder, character, now, dt)
	local state = states[character]
	if not state then
		state = { weight = 0, joints = {}, count = 0, nextScan = 0 }
		states[character] = state
		character.Destroying:Once(function()
			states[character] = nil
		end)
	end
	if state.count < 10 and now >= state.nextScan then
		state.joints, state.count = jointsOf(character)
		state.nextScan = now + 1
	end
	local wanted = choosePose(holder, state, now)
	if wanted then
		state.pose = wanted
	end
	state.weight = math.clamp(state.weight + (if wanted then dt else -dt) * 7, 0, 1)
	if state.weight <= 0 or not state.pose then
		return
	end
	local pose = POSES[state.pose]
	if not pose then
		return
	end
	for name, target in pose(now) do
		local joint = state.joints[name]
		if joint then
			joint.Transform = joint.Transform:Lerp(target, state.weight)
		end
	end
end

function ProceduralAnimator.start()
	-- PreSimulation roda depois do Animator: o que escrevemos aqui vale para o quadro.
	RunService.PreSimulation:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local now = os.clock()
		local function visit(holder, character)
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - camera.CFrame.Position).Magnitude < 200 then
				animate(holder, character, now, dt)
			end
		end
		for _, player in Players:GetPlayers() do
			visit(player, player.Character)
		end
		for _, model in CollectionService:GetTagged("BotParticipante") do
			visit(model, model)
		end
	end)
end

return ProceduralAnimator
