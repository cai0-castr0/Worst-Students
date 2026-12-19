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

local RoundManager = {}
local running = false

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

local function countdown(room): boolean
	setState(RoundState.Intermission, Config.LOBBY_DURATION)
	for timeLeft = Config.LOBBY_DURATION, 1, -1 do
		if #RoomQueue.members(room) < RoomQueue.minPlayers() then
			RoomQueue.setCountdown(room, nil)
			return false
		end
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		RoomQueue.setCountdown(room, timeLeft)
		task.wait(1)
	end
	RoomQueue.setCountdown(room, nil)
	return #RoomQueue.members(room) >= RoomQueue.minPlayers()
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

local function play(players): string
	local present = {}
	for _, player in players do
		if player.Parent == Players and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(present, player)
		end
	end
	if #present < RoomQueue.minPlayers() then
		return "None"
	end
	GameService.start(present)
	GameService.entrance()
	setState(RoundState.Playing, Config.ROUND_DURATION)
	for timeLeft = Config.ROUND_DURATION, 1, -1 do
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
	setState(RoundState.Ending, Config.ENDING_DURATION)
	GameService.stop()
	BotService.clear()
	for timeLeft = Config.ENDING_DURATION, 1, -1 do
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		task.wait(1)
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
			if countdown(room) then
				local players = RoomQueue.lock(room)
				RoomQueue.setBusy(true)
				local participants = table.clone(players)
				if Config.BOTS_ENABLED then
					fillWithBots(participants, room.size - #players)
				end
				local ok, winner = pcall(play, participants)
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
