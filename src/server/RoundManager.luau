--!nonstrict
-- Ciclo autoritativo: fila do lobby, contagem, aula e resultado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RoundState = require(ReplicatedStorage.Shared.RoundState)
local MapService = require(script.Parent.MapService)
local GameService = require(script.Parent.GameService)
local RoomQueue = require(script.Parent.RoomQueue)
local BotService = require(script.Parent.BotService)
local ProgressService = require(script.Parent.ProgressService)
local DataService = require(script.Parent.DataService)

local RoundManager = {}
local running = false
local voteRemote = Instance.new("RemoteEvent")
voteRemote.Name = "VoteMap"
voteRemote.Parent = ReplicatedStorage
local voting = false
local votingRoom = nil
local options = {}
local votes = {}

local function publishVotes()
	for _, name in options do
		local count = 0
		for _, vote in votes do
			if vote == name then
				count += 1
			end
		end
		ReplicatedStorage:SetAttribute("Votos_" .. name, count)
	end
end

local function closeVoting()
	voting = false
	for _, name in options do
		ReplicatedStorage:SetAttribute("Votos_" .. name, nil)
	end
	for player in votes do
		if player.Parent == Players then
			player:SetAttribute("Voto", nil)
		end
	end
	ReplicatedStorage:SetAttribute("MapOptions", nil)
end

function RoundManager.vote(player, name): boolean
	if not voting or type(name) ~= "string" or not table.find(options, name) then
		return false
	end
	if not votingRoom or not table.find(RoomQueue.members(votingRoom), player) then
		return false
	end
	votes[player] = name
	player:SetAttribute("Voto", name)
	publishVotes()
	return true
end
voteRemote.OnServerEvent:Connect(RoundManager.vote)

-- Mais votado vence; empate e ausência de votos são decididos por sorteio.
local function tally(room): string?
	local counts, best = {}, 0
	for player, name in votes do
		if table.find(RoomQueue.members(room), player) then
			counts[name] = (counts[name] or 0) + 1
			best = math.max(best, counts[name])
		end
	end
	local top = {}
	for _, name in options do
		if best > 0 and counts[name] == best then
			table.insert(top, name)
		end
	end
	local pool = if #top > 0 then top else options
	return pool[Random.new():NextInteger(1, math.max(#pool, 1))]
end

local function setState(state: string, timeLeft: number)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_STATE, state)
	print(`[Rodada] {state} ({timeLeft}s)`)
end

local function waitForRoom()
	ReplicatedStorage:SetAttribute(RoundState.ATTR_WINNER, nil)
	setState(RoundState.Waiting, 0)
	RoomQueue.setBusy(false)
	while true do
		local room = RoomQueue.ready()
		if room then
			return room
		end
		task.wait(0.25)
	end
end

local function countdown(room)
	options = MapService.names()
	table.clear(votes)
	votingRoom = room
	if #options > 1 then
		ReplicatedStorage:SetAttribute("MapOptions", table.concat(options, ","))
		voting = true
		publishVotes()
	end
	setState(RoundState.Intermission, Config.LOBBY_DURATION)
	for timeLeft = Config.LOBBY_DURATION, 1, -1 do
		if #RoomQueue.members(room) < RoomQueue.minPlayers() then
			RoomQueue.setCountdown(room, nil)
			closeVoting()
			return nil
		end
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		RoomQueue.setCountdown(room, timeLeft)
		task.wait(1)
	end
	RoomQueue.setCountdown(room, nil)
	local chosen = tally(room)
	closeVoting()
	if #RoomQueue.members(room) >= RoomQueue.minPlayers() then
		return chosen or "SalaDeAula"
	end
	return nil
end

-- Cria bots em paralelo para as vagas que faltam na sala.
local function fillWithBots(participants, missing: number)
	local pending = missing
	for _ = 1, missing do
		task.spawn(function()
			local bot = BotService.create()
			if bot then
				table.insert(participants, bot)
			end
			pending -= 1
		end)
	end
	while pending > 0 do
		task.wait(0.1)
	end
end

local function play(players, mapName, solo): string
	local present = {}
	for _, player in players do
		if player.Parent == Players and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(present, player)
		end
	end
	if #present < RoomQueue.minPlayers() then
		return "None"
	end
	-- Primeiras partidas no Treino: bots no Fácil.
	local difficulty = Config.BOT_DIFFICULTY
	if solo then
		for _, player in present do
			local profile = player.Parent == Players and DataService.get(player)
			if profile and profile.Games < Config.BOT_EASY_GAMES then
				difficulty = "Facil"
			end
		end
	end
	BotService.setLevel(difficulty)
	GameService.start(present, mapName)
	ProgressService.roundStarted(GameService.roster(), mapName)
	BotService.startSchool(MapService.active(), GameService.teacherPosition)
	GameService.entrance()
	local rules = Config.MAP_RULES[mapName]
	local duration = rules and rules.Duracao or Config.ROUND_DURATION
	setState(RoundState.Playing, duration)
	for timeLeft = duration, 1, -1 do
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		local winner = GameService.winner()
		if winner then
			return winner
		end
		task.wait(1)
	end
	return GameService.winner() or "Teacher"
end

local function ending(winner: string)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_WINNER, winner)
	local roster = GameService.roster()
	ProgressService.roundEnded(roster, winner)
	setState(RoundState.Ending, Config.ENDING_DURATION)
	GameService.stop()
	for _, entry in roster do
		if not entry.bot then
			entry.player:SetAttribute("PapelFinal", entry.role)
		end
	end
	BotService.stopSchool()
	BotService.clear()
	for timeLeft = Config.ENDING_DURATION, 1, -1 do
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		task.wait(1)
	end
	-- Quem não jogar a próxima partida não pode ver o resultado dela.
	for _, entry in roster do
		if not entry.bot then
			entry.player:SetAttribute("PapelFinal", nil)
		end
	end
end

function RoundManager.start()
	if running then
		return
	end
	running = true
	MapService.prepare()
	RoomQueue.setup()
	BotService.startAmbient(Config.LOBBY_NPCS)
	Players.PlayerAdded:Connect(GameService.preparePlayer)
	for _, player in Players:GetPlayers() do
		GameService.preparePlayer(player)
	end
	task.spawn(function()
		while true do
			local room = waitForRoom()
			local mapName = countdown(room)
			if mapName then
				local players = RoomQueue.lock(room)
				RoomQueue.setBusy(true)
				local participants = table.clone(players)
				if Config.BOTS_ENABLED then
					fillWithBots(participants, room.size - #players)
				end
				local ok, winner = pcall(play, participants, mapName, room.solo)
				if not ok then
					warn(`[Rodada] Erro na partida: {winner}`)
					winner = "None"
				end
				ending(winner)
				RoomQueue.release(room)
			end
		end
	end)
end

return RoundManager
