--!nonstrict
-- Bots: corpos (rigs) e comportamento de aluno e de professor.
-- Um bot imita o que o GameService usa de um Player (atributos, Character, UserId, Parent),
-- então passa pelas mesmas regras e validações do servidor.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local BotService = {}
local TAG = "BotParticipante"
local bots = {}
local counter = 0
local folder

local Bot = {}
Bot.__index = Bot

function Bot:GetAttribute(name)
	return self.Model:GetAttribute(name)
end

function Bot:SetAttribute(name, value)
	self.Model:SetAttribute(name, value)
end

function Bot:GetAttributeChangedSignal(name)
	return self.Model:GetAttributeChangedSignal(name)
end

local NAMES = { "Ana", "Bruno", "Carla", "Diego", "Elisa", "Fabio", "Gabi", "Hugo", "Iara", "Joao", "Lia", "Mateus" }
local SKINS = {
	Color3.fromRGB(255, 204, 153),
	Color3.fromRGB(234, 184, 146),
	Color3.fromRGB(190, 134, 98),
	Color3.fromRGB(124, 92, 70),
}
local SHIRTS = {
	Color3.fromRGB(92, 153, 178),
	Color3.fromRGB(120, 190, 110),
	Color3.fromRGB(214, 130, 90),
	Color3.fromRGB(180, 110, 200),
	Color3.fromRGB(230, 200, 80),
}
local WALK = "rbxassetid://507777826"
local IDLE = "rbxassetid://507766666"

local function setupMovementAnimations(model, humanoid)
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local function load(id, priority, looped)
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local ok, track = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		if not ok then
			return nil
		end
		track.Priority = priority
		track.Looped = looped
		return track
	end
	local walk = load(WALK, Enum.AnimationPriority.Movement, true)
	local idle = load(IDLE, Enum.AnimationPriority.Idle, true)
	if idle then
		idle:Play()
	end
	if walk then
		humanoid.Running:Connect(function(speed)
			if speed > 0.5 then
				if not walk.IsPlaying then
					walk:Play(0.2)
				end
				walk:AdjustSpeed(math.clamp(speed / 14, 0.5, 1.5))
			else
				walk:Stop(0.2)
			end
		end)
	end
end

function BotService.create()
	local random = Random.new()
	local description = Instance.new("HumanoidDescription")
	local skin = SKINS[random:NextInteger(1, #SKINS)]
	local shirt = SHIRTS[random:NextInteger(1, #SHIRTS)]
	description.HeadColor, description.TorsoColor = skin, shirt
	description.LeftArmColor, description.RightArmColor = skin, skin
	description.LeftLegColor, description.RightLegColor = Color3.fromRGB(60, 70, 90), Color3.fromRGB(60, 70, 90)
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	description:Destroy()
	if not ok or not model then
		warn(`[Bots] Não foi possível criar o corpo do bot: {model}`)
		return nil
	end
	counter += 1
	local name = NAMES[(counter - 1) % #NAMES + 1]
	model.Name = `Bot{counter}`
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	humanoid.DisplayName = `[BOT] {name}`
	humanoid.WalkSpeed = Config.BOT_WALK_SPEED
	if not folder or not folder.Parent then
		folder = Instance.new("Folder")
		folder.Name = "Bots"
		folder.Parent = Workspace
	end
	model:PivotTo(CFrame.new(random:NextNumber(-10, 10), 6, 120))
	model.Parent = folder
	CollectionService:AddTag(model, TAG)
	pcall(function()
		model.HumanoidRootPart:SetNetworkOwner(nil)
	end)
	setupMovementAnimations(model, humanoid)
	local bot = setmetatable({
		Model = model,
		Character = model,
		Name = model.Name,
		DisplayName = humanoid.DisplayName,
		UserId = -counter,
		IsBot = true,
		Parent = Players,
		Team = nil,
		Neutral = true,
		running = true,
		CharacterAdded = Instance.new("BindableEvent").Event,
	}, Bot)
	table.insert(bots, bot)
	return bot
end

function BotService.fromModel(model)
	for _, bot in bots do
		if bot.Model == model then
			return bot
		end
	end
	return nil
end

function BotService.remove(bot)
	bot.running = false
	bot.Parent = nil
	if bot.Model then
		bot.Model:Destroy()
	end
	local index = table.find(bots, bot)
	if index then
		table.remove(bots, index)
	end
end

function BotService.clear()
	for index = #bots, 1, -1 do
		BotService.remove(bots[index])
	end
end

local function rootOf(bot)
	return bot.Model:FindFirstChild("HumanoidRootPart")
end

-- Caminha até o ponto (com caminho calculado quando possível). Retorna se chegou.
local function moveTo(bot, target, timeout)
	local humanoid = bot.Model:FindFirstChildOfClass("Humanoid")
	local root = rootOf(bot)
	if not humanoid or not root then
		return false
	end
	local points = { target }
	local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = false })
	local ok = pcall(function()
		path:ComputeAsync(root.Position, target)
	end)
	if ok and path.Status == Enum.PathStatus.Success then
		points = {}
		for _, waypoint in path:GetWaypoints() do
			table.insert(points, waypoint.Position)
		end
	end
	local deadline = os.clock() + timeout
	for _, point in points do
		humanoid:MoveTo(point)
		while bot.running and os.clock() < deadline do
			local delta = Vector3.new(point.X - root.Position.X, 0, point.Z - root.Position.Z)
			if delta.Magnitude < 2.5 then
				break
			end
			task.wait(0.1)
		end
		if not bot.running or os.clock() >= deadline then
			break
		end
	end
	local delta = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	return bot.running and delta.Magnitude < 4
end

local function faceTowards(bot, position)
	local root = rootOf(bot)
	if root then
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(position.X, root.Position.Y, position.Z))
	end
end

local function studentBrain(bot, api)
	local random = Random.new()
	task.wait(random:NextNumber(1, 3))
	while bot.running and api.active() do
		if not api.eligible(bot, "Aluno") then
			task.wait(1)
			continue
		end
		local choices = {}
		for _, point in api.taskPoints() do
			if not api.occupied(point) then
				table.insert(choices, point)
			end
		end
		local point = choices[random:NextInteger(1, math.max(#choices, 1))]
		if not point then
			task.wait(1)
			continue
		end
		local part = point.part
		local target = Vector3.new(part.Position.X + part.Size.X / 2 + 2.5, 3, part.Position.Z)
		moveTo(bot, target, 14)
		-- Espera o professor parar de olhar, com um limite de paciência.
		local waited = 0
		while bot.running and api.active() and api.isWatching(bot) and waited < Config.BOT_PATIENCE do
			waited += 0.25
			task.wait(0.25)
		end
		if not (bot.running and api.active() and api.eligible(bot, "Aluno")) then
			continue
		end
		faceTowards(bot, part.Position)
		point.begin(bot)
		local startedAt = os.clock()
		local reaction = random:NextNumber(Config.BOT_REACTION_MIN, Config.BOT_REACTION_MAX)
		local watchedSince = nil
		while
			bot.running
			and api.active()
			and bot:GetAttribute("FazendoTarefa")
			and os.clock() - startedAt < point.definition.Duration + 0.1
		do
			task.wait(0.15)
			if api.isWatching(bot) then
				watchedSince = watchedSince or os.clock()
				if os.clock() - watchedSince >= reaction then
					point.cancel(bot)
					break
				end
			else
				watchedSince = nil
			end
		end
		if bot:GetAttribute("FazendoTarefa") and os.clock() - startedAt >= point.definition.Duration then
			point.finish(bot)
		end
		task.wait(random:NextNumber(1, 3))
	end
end

local function teacherBrain(bot, api)
	local random = Random.new()
	local lastCatch = 0
	task.spawn(function()
		local seen = {}
		while bot.running and api.active() do
			task.wait(0.2)
			if bot:GetAttribute("DeCostas") then
				table.clear(seen)
				continue
			end
			for _, student in api.students() do
				if student:GetAttribute("FazendoTarefa") and api.canSee(bot, student) then
					seen[student] = seen[student] or os.clock()
					if
						os.clock() - seen[student] >= Config.BOT_CATCH_DELAY
						and os.clock() - lastCatch >= 1.5
					then
						api.tryCatch(bot, student)
						lastCatch = os.clock()
						seen[student] = nil
					end
				else
					seen[student] = nil
				end
			end
		end
	end)
	task.wait(random:NextNumber(2, 4))
	while bot.running and api.active() do
		local board = api.board()
		if board and random:NextNumber() < 0.3 then
			local part = board.part
			local target = Vector3.new(part.Position.X + random:NextNumber(-5, 5), 3, part.Position.Z + 3.5)
			if moveTo(bot, target, 14) then
				faceTowards(bot, part.Position)
				board.begin(bot)
				task.wait(3.3)
				board.stop(bot)
			end
		else
			local points = api.patrolPoints()
			local target = points[random:NextInteger(1, math.max(#points, 1))]
			if target then
				moveTo(bot, target, 14)
				local students = api.students()
				local watched = students[random:NextInteger(1, math.max(#students, 1))]
				local root = watched and watched.Character and watched.Character:FindFirstChild("HumanoidRootPart")
				if root then
					faceTowards(bot, root.Position)
				end
				task.wait(random:NextNumber(1, 2.2))
			else
				task.wait(1)
			end
		end
	end
end

function BotService.think(bot, role, api)
	task.spawn(function()
		local ok, err = pcall(if role == "Professor" then teacherBrain else studentBrain, bot, api)
		if not ok then
			warn(`[Bots] {bot.Name}: {err}`)
		end
	end)
end

BotService.TAG = TAG

return BotService
