--!strict
-- Ciclo de rodadas: Waiting -> Intermission -> Playing -> Ending -> Intermission...
-- O estado e o tempo restante ficam em atributos de ReplicatedStorage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RoundState = require(ReplicatedStorage.Shared.RoundState)

local RoundManager = {}

local function setState(state: string, timeLeft: number)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_STATE, state)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
	print(`[Rodada] {state} ({timeLeft}s)`)
end

local function hasEnoughPlayers(): boolean
	return #Players:GetPlayers() >= Config.MIN_PLAYERS
end

-- Conta de `duration` até 0, atualizando o atributo a cada segundo.
-- Para antes se `shouldStop` retornar true. Retorna true se o tempo acabou.
local function countdown(duration: number, shouldStop: () -> boolean): boolean
	for timeLeft = duration, 1, -1 do
		ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, timeLeft)
		if shouldStop() then
			return false
		end
		task.wait(1)
	end
	ReplicatedStorage:SetAttribute(RoundState.ATTR_TIME_LEFT, 0)
	-- Um jogador pode ter saído durante o último segundo da contagem.
	return not shouldStop()
end

local function waitForPlayers()
	setState(RoundState.Waiting, 0)
	while not hasEnoughPlayers() do
		Players.PlayerAdded:Wait()
	end
end

-- Retorna true se a contagem terminou com jogadores suficientes.
local function runIntermission(): boolean
	setState(RoundState.Intermission, Config.LOBBY_DURATION)
	return countdown(Config.LOBBY_DURATION, function()
		return not hasEnoughPlayers()
	end)
end

-- Retorna o vencedor da aula. Por enquanto, se o tempo acaba, os Alunos vencem.
-- As condições de vitória (tarefas e flagras) entram nas próximas features.
local function runPlaying(): string
	setState(RoundState.Playing, Config.ROUND_DURATION)
	local timeUp = countdown(Config.ROUND_DURATION, function()
		return not hasEnoughPlayers()
	end)
	if timeUp then
		return "Students"
	end
	return "None" -- jogadores saíram no meio da aula
end

local function runEnding(winner: string)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_WINNER, winner)
	setState(RoundState.Ending, Config.ENDING_DURATION)
	countdown(Config.ENDING_DURATION, function()
		return false
	end)
	ReplicatedStorage:SetAttribute(RoundState.ATTR_WINNER, nil)
end

function RoundManager.start()
	task.spawn(function()
		while true do
			waitForPlayers()
			if runIntermission() then
				runEnding(runPlaying())
			end
		end
	end)
end

return RoundManager
