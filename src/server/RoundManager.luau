--!strict
-- Ciclo autoritativo: espera, intervalo, aula e resultado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RoundState = require(ReplicatedStorage.Shared.RoundState)
local MapService = require(script.Parent.MapService)
local GameService = require(script.Parent.GameService)

local RoundManager = {}
local running = false

local function readyPlayers(): { Player }
	local result = {}
	for _, player in Players:GetPlayers() do
		if
			player.Presence == Enum.PlayerPresence.Connected
			and player.Character
			and player.Character:FindFirstChild("HumanoidRootPart")
		then
			table.insert(result, player)
		end
	end
	return result
end

local function setState(state: string, timeLeft: number)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_STATE, state)
	print(`[Rodada] {state} ({timeLeft}s)`)
end

local function waitForPlayers()
	setState(RoundState.Waiting, 0)
	while #readyPlayers() < Config.MIN_PLAYERS do
		task.wait(1)
	end
end

local function intermission(): boolean
	ReplicatedStorage:SetAttribute(RoundState.ATTR_WINNER, nil)
	setState(RoundState.Intermission, Config.LOBBY_DURATION)
	for timeLeft = Config.LOBBY_DURATION, 1, -1 do
		if #readyPlayers() < Config.MIN_PLAYERS then
			return false
		end
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		task.wait(1)
	end
	return #readyPlayers() >= Config.MIN_PLAYERS
end

local function play(): string
	local players = readyPlayers()
	if #players < Config.MIN_PLAYERS then
		return "None"
	end
	GameService.start(players)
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
	Players.PlayerAdded:Connect(GameService.preparePlayer)
	for _, player in Players:GetPlayers() do
		GameService.preparePlayer(player)
	end
	task.spawn(function()
		while true do
			waitForPlayers()
			if intermission() then
				local ok, winner = pcall(play)
				if not ok then
					warn(`[Rodada] Erro na partida: {winner}`)
					winner = "None"
				end
				ending(winner)
			end
		end
	end)
end

return RoundManager
