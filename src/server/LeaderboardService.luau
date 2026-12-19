--!nonstrict
-- 4.4 — Placar global de vitórias no lobby (OrderedDataStore). As gravações são agrupadas e
-- a leitura é periódica; se o serviço falhar, o quadro mostra o aviso e tenta de novo depois.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local LeaderboardService = {}
local pending = {} -- [userId] = vitórias a gravar
local names = {} -- [userId] = nome (cache)
local store = nil
local label = nil

function LeaderboardService.setStore(custom)
	store = custom
end

local function getStore()
	if store then
		return store
	end
	local name = Config.LEADERBOARD_NAME .. (if RunService:IsStudio() then "_Studio" else "")
	local ok, result = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, name)
	if ok then
		store = result
	end
	return store
end

function LeaderboardService.submit(player, wins)
	if typeof(player) == "Instance" and type(wins) == "number" then
		pending[player.UserId] = wins
	end
end

local function nameOf(userId)
	if names[userId] then
		return names[userId]
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		names[userId] = player.DisplayName
		return names[userId]
	end
	local ok, result = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	names[userId] = if ok then result else "Jogador"
	return names[userId]
end

-- Quadro na parede direita do lobby (o da esquerda mostra as aulas do dia).
local function board()
	local lobby = Workspace:FindFirstChild("Lobby")
	if not lobby then
		return nil
	end
	local part = lobby:FindFirstChild("PlacarGlobal")
	if not part then
		part = Instance.new("Part")
		part.Name = "PlacarGlobal"
		part.Anchored = true
		part.CanCollide = false
		part.Size = Vector3.new(0.4, 12, 22)
		part.Position = Vector3.new(39.8, 9, 75)
		part.Color = Color3.fromRGB(28, 39, 52)
		part.Parent = lobby
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Texto"
		gui.Face = Enum.NormalId.Left
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 30
		gui.Parent = part
		local text = Instance.new("TextLabel")
		text.Name = "Rotulo"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.TextColor3 = Color3.fromRGB(250, 244, 220)
		text.Font = Enum.Font.Cartoon
		text.TextScaled = true
		text.Text = "MAIS VITÓRIAS\nCarregando..."
		text.Parent = gui
	end
	return part.Texto.Rotulo
end

local function flush()
	local target = getStore()
	if not target then
		return
	end
	for userId, wins in pending do
		pending[userId] = nil
		local ok, err = pcall(target.SetAsync, target, tostring(userId), wins)
		if not ok then
			warn(`[Placar] Falha ao gravar {userId}: {err}`)
			pending[userId] = pending[userId] or wins -- tenta de novo na próxima rodada
		end
	end
end

-- Lê o topo do placar e escreve no quadro. Retorna a lista lida (usada nos testes).
function LeaderboardService.refresh()
	if not (label and label:IsDescendantOf(Workspace)) then
		label = board()
	end
	local target = getStore()
	local ok, entries = false, nil
	if target then
		ok, entries = pcall(function()
			return target:GetSortedAsync(false, Config.LEADERBOARD_SIZE):GetCurrentPage()
		end)
	end
	if not ok then
		if label then
			label.Text = "MAIS VITÓRIAS\nPlacar indisponível agora"
		end
		return nil
	end
	local lines = { "MAIS VITÓRIAS" }
	for rank, entry in entries do
		local userId = tonumber(entry.key)
		table.insert(lines, `{rank}. {if userId then nameOf(userId) else entry.key} — {entry.value}`)
	end
	if #entries == 0 then
		table.insert(lines, "Ninguém venceu ainda.\nSeja o primeiro!")
	end
	if label then
		label.Text = table.concat(lines, "\n")
	end
	return entries
end

LeaderboardService.flush = flush

function LeaderboardService.start()
	task.spawn(function()
		while true do
			flush()
			LeaderboardService.refresh()
			task.wait(Config.LEADERBOARD_REFRESH)
		end
	end)
	game:BindToClose(flush)
end

return LeaderboardService
