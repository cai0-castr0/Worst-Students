--!nonstrict
-- 4.1 — Progresso salvo por jogador (DataStore) com novas tentativas, trava de sessão e salvamento
-- ao sair, automático e no encerramento do servidor. Se o carregamento falhar, o jogador joga
-- normalmente, mas nada é salvo nesta sessão (evita apagar o progresso verdadeiro).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local DataService = {}
local SCHEMA = 1
local RETRIES = 4

local profiles = {} -- [player] = { data, persistent, dirty }
local loadedCallbacks = {}
local store = nil
local closing = false

function DataService.defaults()
	return {
		Version = SCHEMA,
		Coins = 0,
		Wins = 0,
		Games = 0,
		Tasks = 0,
		Catches = 0,
		Owned = {}, -- [id do cosmético] = true
		Equipped = {}, -- [slot] = id
		Tutorial = {}, -- [papel] = true
		Badges = {}, -- [nome] = true depois de concedida
		Onboarding = 0, -- último passo do funil de entrada registrado
	}
end

-- Completa campos novos sem perder os antigos (dados salvos por versões anteriores).
local function reconcile(data)
	local result = if type(data) == "table" then data else {}
	for key, value in DataService.defaults() do
		if result[key] == nil then
			result[key] = value
		end
	end
	result.Version = SCHEMA
	return result
end

-- Armazenamento em memória com a mesma interface do DataStore: usado no Studio sem acesso
-- às APIs e nos testes (permite simular falhas e reconexão).
local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, item in value do
		copy[key] = deepCopy(item)
	end
	return copy
end

function DataService.memoryStore()
	local memory = { values = {}, failures = 0 }
	local function maybeFail()
		if memory.failures > 0 then
			memory.failures -= 1
			error("falha simulada do DataStore")
		end
	end
	function memory:GetAsync(key)
		maybeFail()
		return deepCopy(self.values[key])
	end
	function memory:UpdateAsync(key, transform)
		maybeFail()
		local result = transform(deepCopy(self.values[key]))
		if result == nil then
			return nil
		end
		self.values[key] = deepCopy(result)
		return deepCopy(result)
	end
	return memory
end

function DataService.setStore(custom)
	store = custom
end

local function getStore()
	if store then
		return store
	end
	if not Config.DATA_STORE_ENABLED then
		store = DataService.memoryStore()
		return store
	end
	local name = Config.DATA_STORE_NAME .. (if RunService:IsStudio() then "_Studio" else "")
	local ok, result = pcall(DataStoreService.GetDataStore, DataStoreService, name)
	if ok then
		store = result
	else
		warn(`[Dados] DataStore indisponível ({result}); progresso só em memória.`)
		store = DataService.memoryStore()
	end
	return store
end

local function keyOf(player)
	return "Jogador_" .. player.UserId
end

local function retry(callback)
	local lastError = nil
	for attempt = 1, RETRIES do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		lastError = result
		if attempt < RETRIES then
			task.wait(if RunService:IsStudio() then 0.2 else 2 ^ attempt)
		end
	end
	return false, lastError
end

local function publish(player, profile)
	player:SetAttribute("DadosCarregados", true)
	player:SetAttribute("DadosSalvos", profile.persistent)
	for _, callback in loadedCallbacks do
		task.spawn(callback, player, profile.data)
	end
end

local loading = {}

function DataService.load(player)
	if profiles[player] then
		return profiles[player].data
	end
	if loading[player] then
		return DataService.waitFor(player, 60)
	end
	loading[player] = true
	local session = { JobId = game.JobId, Time = os.time() }
	local locked = false
	local function acquire()
		return retry(function()
			return getStore():UpdateAsync(keyOf(player), function(old)
				local current = reconcile(old)
				local lock = current.Lock
				if
					lock
					and lock.JobId ~= session.JobId
					and os.time() - (lock.Time or 0) < Config.DATA_LOCK_TIMEOUT
				then
					locked = true
					return nil -- outro servidor ainda está com o jogador; não altera
				end
				locked = false
				current.Lock = session
				return current
			end)
		end)
	end
	local ok, data = acquire()
	-- Trava de outro servidor: espera ele salvar e liberar (troca rápida de servidor).
	local waited = 0
	while ok and locked and waited < 3 and player.Parent == Players do
		waited += 1
		task.wait(if RunService:IsStudio() then 0.2 else 5)
		ok, data = acquire()
	end
	local profile
	if ok and not locked then
		profile = { data = reconcile(data), persistent = true, dirty = false }
	else
		warn(
			`[Dados] Não foi possível carregar {player.Name}: {if locked
				then "sessão em outro servidor"
				else data}`
		)
		profile = { data = reconcile(nil), persistent = false, dirty = false }
	end
	profile.data.Lock = nil
	profiles[player] = profile
	loading[player] = nil
	if player.Parent ~= Players then
		DataService.release(player) -- saiu durante o carregamento: libera a trava
		return nil
	end
	publish(player, profile)
	return profile.data
end

-- Salva o perfil; release = true libera a trava (jogador saindo ou servidor fechando).
function DataService.save(player, release)
	local profile = profiles[player]
	if not profile or not profile.persistent then
		return false
	end
	local snapshot = deepCopy(profile.data)
	snapshot.Lock = if release then nil else { JobId = game.JobId, Time = os.time() }
	local stolen = false
	local ok, err = retry(function()
		return getStore():UpdateAsync(keyOf(player), function(old)
			local lock = type(old) == "table" and old.Lock
			if lock and lock.JobId ~= game.JobId then
				stolen = true
				return nil -- outro servidor assumiu; não sobrescreve
			end
			return snapshot
		end)
	end)
	if not ok then
		warn(`[Dados] Falha ao salvar {player.Name}: {err}`)
		return false
	end
	if stolen then
		warn(`[Dados] {player.Name} está em outro servidor; salvamento ignorado.`)
		profile.persistent = false
		return false
	end
	profile.dirty = false
	return true
end

function DataService.get(player)
	local profile = profiles[player]
	return profile and profile.data
end

function DataService.isPersistent(player): boolean
	local profile = profiles[player]
	return profile ~= nil and profile.persistent
end

-- Espera o perfil carregar (ou o tempo acabar). Retorna os dados ou nil.
function DataService.waitFor(player, timeout)
	local deadline = os.clock() + (timeout or 15)
	while not profiles[player] and player.Parent == Players and os.clock() < deadline do
		task.wait(0.1)
	end
	return DataService.get(player)
end

-- Altera os dados em memória; o salvamento acontece depois (automático, ao sair ou com save()).
function DataService.update(player, callback)
	local profile = profiles[player]
	if not profile then
		return false
	end
	callback(profile.data)
	profile.dirty = true
	return true
end

function DataService.onLoaded(callback)
	table.insert(loadedCallbacks, callback)
	for player, profile in profiles do
		task.spawn(callback, player, profile.data)
	end
end

-- Remove o perfil da memória depois de salvar (também usado nos testes para simular reconexão).
function DataService.release(player)
	if profiles[player] then
		DataService.save(player, true)
		profiles[player] = nil
	end
end

function DataService.start()
	Players.PlayerAdded:Connect(DataService.load)
	for _, player in Players:GetPlayers() do
		task.spawn(DataService.load, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		if not closing then
			DataService.release(player)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(Config.DATA_AUTOSAVE)
			for player, profile in profiles do
				if profile.dirty then
					task.spawn(DataService.save, player, false)
				end
			end
		end
	end)
	game:BindToClose(function()
		closing = true
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				DataService.save(player, true)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return DataService
