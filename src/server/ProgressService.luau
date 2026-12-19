--!nonstrict
-- 4.2 Moedas, 4.3 Leaderstats, 4.8 Tutorial (registro) e 4.10 Insígnias.
-- Bots nunca ganham nada; partidas com bots rendem menos moedas (Config.REWARDS.BotMultiplier).
local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local DataService = require(script.Parent.DataService)
local GameService = require(script.Parent.GameService)
local LeaderboardService = require(script.Parent.LeaderboardService)
local AnalyticsTracker = require(script.Parent.AnalyticsTracker)

local ProgressService = {}
local multiplier = 1
local roundCoins = {} -- [player] = moedas ganhas na partida atual
local roundMap = nil
local awarding = {} -- [player .. nome] = true enquanto a insígnia está sendo concedida

local tutorialEvent = Instance.new("RemoteEvent")
tutorialEvent.Name = "TutorialConcluido"
tutorialEvent.Parent = ReplicatedStorage

local function real(player)
	return typeof(player) == "Instance" and player:IsA("Player") and player.Parent == Players
end

local function leaderstats(player)
	local folder = player:FindFirstChild("leaderstats")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "leaderstats"
		for _, name in { "Moedas", "Vitórias" } do
			local value = Instance.new("IntValue")
			value.Name = name
			value.Parent = folder
		end
		folder.Parent = player
	end
	return folder
end

-- Copia o perfil para a lista de jogadores e para atributos que a interface lê.
function ProgressService.sync(player)
	local data = DataService.get(player)
	if not data or not real(player) then
		return
	end
	local folder = leaderstats(player)
	folder["Moedas"].Value = data.Coins
	folder["Vitórias"].Value = data.Wins
	player:SetAttribute("Moedas", data.Coins)
	player:SetAttribute("Vitorias", data.Wins)
	player:SetAttribute("Tutorial_Aluno", data.Tutorial.Aluno == true)
	player:SetAttribute("Tutorial_Professor", data.Tutorial.Professor == true)
end

-- 4.10: concede uma insígnia configurada uma única vez; tenta de novo na próxima entrada se falhar.
function ProgressService.award(player, name)
	local id = Config.BADGES[name]
	local data = DataService.get(player)
	local key = tostring(player.UserId) .. name
	if not id or id == 0 or not data or data.Badges[name] or awarding[key] or not real(player) then
		return
	end
	awarding[key] = true
	local ok, result = pcall(BadgeService.UserHasBadgeAsync, BadgeService, player.UserId, id)
	if ok and not result then
		ok, result = pcall(BadgeService.AwardBadgeAsync, BadgeService, player.UserId, id)
	end
	awarding[key] = nil
	if ok and result then
		DataService.update(player, function(profile)
			profile.Badges[name] = true
		end)
	elseif not ok then
		warn(`[Insígnias] Falha ao conceder {name} a {player.Name}: {result}`)
	end
end

local function checkBadges(player)
	local data = DataService.get(player)
	if not data then
		return
	end
	if data.Wins >= 1 then
		task.spawn(ProgressService.award, player, "PrimeiraVitoria")
	end
	if data.Catches >= 1 then
		task.spawn(ProgressService.award, player, "PrimeiroFlagra")
	end
	if data.Tasks >= Config.BADGE_TASKS then
		task.spawn(ProgressService.award, player, "CemTarefas")
	end
end

-- Credita moedas no perfil e no resumo da partida.
function ProgressService.credit(player, base, source)
	if not real(player) or base <= 0 then
		return 0
	end
	local amount = math.max(1, math.floor(base * multiplier + 0.5))
	local balance = 0
	local ok = DataService.update(player, function(profile)
		profile.Coins += amount
		balance = profile.Coins
	end)
	if not ok then
		return 0
	end
	roundCoins[player] = (roundCoins[player] or 0) + amount
	player:SetAttribute("MoedasRodada", roundCoins[player])
	ProgressService.sync(player)
	AnalyticsTracker.coinsEarned(player, amount, balance, source)
	return amount
end

local function onStat(kind, player, value)
	if not real(player) then
		return
	end
	if kind == "Task" then
		DataService.update(player, function(profile)
			profile.Tasks += 1
		end)
		ProgressService.credit(player, Config.REWARDS.TaskPoint * (value or 1), "Tarefa")
	elseif kind == "Catch" then
		DataService.update(player, function(profile)
			profile.Catches += 1
		end)
		ProgressService.credit(player, Config.REWARDS.Catch, "Flagra")
	end
	checkBadges(player)
end

function ProgressService.roundStarted(roster, mapName)
	table.clear(roundCoins)
	roundMap = mapName
	multiplier = 1
	for _, entry in roster do
		if entry.bot then
			multiplier = Config.REWARDS.BotMultiplier
		end
	end
	for _, entry in roster do
		if real(entry.player) then
			entry.player:SetAttribute("MoedasRodada", 0)
			AnalyticsTracker.onboarding(entry.player, AnalyticsTracker.Steps.PrimeiraPartida)
			AnalyticsTracker.custom(entry.player, "PartidaIniciada", 1, roundMap, entry.role)
		end
	end
end

-- Recompensa de fim de partida: participação para todos e vitória para o lado vencedor.
function ProgressService.roundEnded(roster, winner)
	if winner ~= "Students" and winner ~= "Teacher" then
		return -- partida cancelada (professor saiu ou erro): sem recompensa de fim
	end
	for _, entry in roster do
		local player = entry.player
		if real(player) and DataService.get(player) then
			local won = (winner == "Students" and entry.role == "Aluno")
				or (winner == "Teacher" and entry.role == "Professor")
			DataService.update(player, function(profile)
				profile.Games += 1
				if won then
					profile.Wins += 1
				end
			end)
			ProgressService.credit(player, Config.REWARDS.Participation, "Participacao")
			if won then
				ProgressService.credit(player, Config.REWARDS.Win, "Vitoria")
				LeaderboardService.submit(player, DataService.get(player).Wins)
			end
			ProgressService.sync(player)
			checkBadges(player)
			AnalyticsTracker.onboarding(player, AnalyticsTracker.Steps.PrimeiraPartidaConcluida)
			AnalyticsTracker.custom(
				player,
				"PartidaTerminada",
				1,
				roundMap,
				entry.role,
				if won then "Venceu" else "Perdeu"
			)
			task.spawn(DataService.save, player, false)
		end
	end
end

local function onTutorial(player, role)
	if (role ~= "Aluno" and role ~= "Professor") or not DataService.get(player) then
		return
	end
	if DataService.get(player).Tutorial[role] then
		return
	end
	DataService.update(player, function(profile)
		profile.Tutorial[role] = true
	end)
	ProgressService.sync(player)
	AnalyticsTracker.onboarding(player, AnalyticsTracker.Steps.TutorialVisto)
	AnalyticsTracker.custom(player, "TutorialConcluido", 1, role)
end

function ProgressService.start()
	AnalyticsTracker.start()
	GameService.onStat(onStat)
	tutorialEvent.OnServerEvent:Connect(onTutorial)
	DataService.onLoaded(function(player)
		ProgressService.sync(player)
		checkBadges(player) -- insígnias que falharam antes
	end)
	Players.PlayerRemoving:Connect(function(player)
		roundCoins[player] = nil
	end)
end

return ProgressService
