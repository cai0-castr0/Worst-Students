--!nonstrict
-- 4.9 — Eventos de analytics: funil de entrada (uma vez por jogador), partidas, abandono,
-- retorno e economia. Falhas do serviço nunca atrapalham a partida.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.DataService)

local AnalyticsTracker = {}
-- Passos do funil de entrada, na ordem em que um jogador novo passa por eles.
AnalyticsTracker.Steps = {
	Entrou = 1,
	EntrouNaFila = 2,
	PrimeiraPartida = 3,
	TutorialVisto = 4,
	PrimeiraPartidaConcluida = 5,
}
local STEP_NAMES = {
	"Entrou no jogo",
	"Entrou na fila de uma sala",
	"Começou a primeira partida",
	"Viu o tutorial",
	"Terminou a primeira partida",
}
local queued = {} -- [player] = true depois do primeiro evento de fila na sessão

local function fields(first, second, third)
	local result = {}
	local keys = Enum.AnalyticsCustomFieldKeys
	if first then
		result[keys.CustomField01.Name] = first
	end
	if second then
		result[keys.CustomField02.Name] = second
	end
	if third then
		result[keys.CustomField03.Name] = third
	end
	return result
end

local function safe(method, ...)
	local ok, err = pcall(method, AnalyticsService, ...)
	if not ok then
		warn(`[Analytics] {err}`)
	end
end

local function real(player)
	return typeof(player) == "Instance" and player.Parent == Players
end

-- Registra o passo do funil só na primeira vez (o passo alcançado fica salvo no perfil).
function AnalyticsTracker.onboarding(player, step)
	local data = real(player) and DataService.get(player)
	if not data or (data.Onboarding or 0) >= step then
		return
	end
	-- Passos pulados (por exemplo, quem já jogou antes desta versão) são registrados em ordem.
	for current = (data.Onboarding or 0) + 1, step do
		safe(AnalyticsService.LogOnboardingFunnelStepEvent, player, current, STEP_NAMES[current])
	end
	DataService.update(player, function(profile)
		profile.Onboarding = step
	end)
end

function AnalyticsTracker.custom(player, name, value, first, second, third)
	if real(player) then
		safe(AnalyticsService.LogCustomEvent, player, name, value or 1, fields(first, second, third))
	end
end

function AnalyticsTracker.coinsEarned(player, amount, balance, source)
	if real(player) and amount > 0 then
		safe(
			AnalyticsService.LogEconomyEvent,
			player,
			Enum.AnalyticsEconomyFlowType.Source,
			"Moedas",
			amount,
			balance,
			Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
			source
		)
	end
end

function AnalyticsTracker.coinsSpent(player, amount, balance, itemId)
	if real(player) and amount > 0 then
		safe(
			AnalyticsService.LogEconomyEvent,
			player,
			Enum.AnalyticsEconomyFlowType.Sink,
			"Moedas",
			amount,
			balance,
			Enum.AnalyticsEconomyTransactionType.Shop.Name,
			itemId
		)
	end
end

function AnalyticsTracker.start()
	DataService.onLoaded(function(player, data)
		AnalyticsTracker.onboarding(player, AnalyticsTracker.Steps.Entrou)
		if (data.Games or 0) > 0 then
			AnalyticsTracker.custom(player, "Retorno", 1, `{data.Games} partidas`)
		end
		player:GetAttributeChangedSignal("FilaTexto"):Connect(function()
			if player:GetAttribute("FilaTexto") and not queued[player] then
				queued[player] = true
				AnalyticsTracker.onboarding(player, AnalyticsTracker.Steps.EntrouNaFila)
				AnalyticsTracker.custom(player, "EntrouNaFila")
			end
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		queued[player] = nil
		local role = player:GetAttribute("Role")
		local state = ReplicatedStorage:GetAttribute("RoundState")
		if state == "Playing" and (role == "Aluno" or role == "Professor") then
			AnalyticsTracker.custom(player, "SaiuNaPartida", 1, role)
		end
	end)
end

return AnalyticsTracker
