--!nonstrict
-- Filas dos quadrados do lobby: quem está sobre um quadrado entra na fila daquela sala.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local LobbyService = require(script.Parent.LobbyService)

local RoomQueue = {}
local rooms = {}
local lockedPlayers = {}
local busy = false
local started = false

function RoomQueue.minPlayers(): number
	return if Config.BOTS_ENABLED then 1 else Config.MIN_PLAYERS
end

local function connected(player)
	return player.Parent == Players
end

local function onPad(room, player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	local position = room.pad.CFrame:PointToObjectSpace(root.Position)
	local half = room.pad.Size / 2
	return math.abs(position.X) <= half.X and math.abs(position.Z) <= half.Z and position.Y > -2 and position.Y < 8
end

local function statusText(room): string
	local count = #room.members
	local line
	if room.locked then
		return `{room.name}\nPartida em andamento`
	elseif room.countdown then
		line = `Começando em {room.countdown}s`
	elseif count >= RoomQueue.minPlayers() then
		if count >= room.size or room.solo then
			line = "Pronta!"
		else
			local left = math.max(0, math.ceil(Config.QUEUE_WAIT - (os.clock() - room.since)))
			line = `Começa em {left}s` .. (if Config.BOTS_ENABLED then " (bots completam)" else "")
		end
	elseif busy then
		line = "Fila aberta"
	else
		line = "Pise para entrar"
	end
	return `{room.name}\n{count}/{room.size}\n{line}`
end

local function sameMembers(a, b): boolean
	if #a ~= #b then
		return false
	end
	local set = {}
	for _, player in a do
		set[player] = true
	end
	for _, player in b do
		if not set[player] then
			return false
		end
	end
	return true
end

local function refresh()
	local assigned = {}
	for _, room in rooms do
		if not room.locked then
			local list = {}
			for _, player in Players:GetPlayers() do
				if
					connected(player)
					and not lockedPlayers[player]
					and not assigned[player]
					and onPad(room, player)
				then
					assigned[player] = room
					table.insert(list, player)
				end
			end
			if not sameMembers(list, room.members) then
				room.since = os.clock()
			end
			for _, player in room.members do
				if assigned[player] ~= room and connected(player) then
					player:SetAttribute("FilaTexto", nil)
				end
			end
			room.members = list
		else
			for index = #room.members, 1, -1 do
				if not connected(room.members[index]) then
					table.remove(room.members, index)
				end
			end
		end
		local text = statusText(room)
		if room.label.Text ~= text then
			room.label.Text = text
		end
		if not room.locked then
			for _, player in room.members do
				player:SetAttribute("FilaTexto", text)
			end
		end
	end
end

function RoomQueue.setup()
	if started then
		return
	end
	started = true
	local lobby = LobbyService.build()
	local pads = lobby:WaitForChild("Salas")
	for index, definition in Config.ROOMS do
		local pad = pads:WaitForChild(`Sala_{index}`)
		local post = pads:WaitForChild(`Cartaz_{index}`)
		table.insert(rooms, {
			index = index,
			name = definition.Name,
			size = definition.Size,
			solo = definition.Solo,
			pad = pad,
			label = post.Painel.Texto,
			members = {},
			since = os.clock(),
			locked = false,
			countdown = nil,
		})
	end
	task.spawn(function()
		while true do
			refresh()
			task.wait(0.2)
		end
	end)
end

function RoomQueue.rooms()
	return rooms
end

-- Retorna a primeira sala pronta para começar, se houver.
function RoomQueue.ready()
	for _, room in rooms do
		local count = #room.members
		if not room.locked and count >= RoomQueue.minPlayers() then
			if count >= room.size or room.solo or os.clock() - room.since >= Config.QUEUE_WAIT then
				return room
			end
		end
	end
	return nil
end

function RoomQueue.members(room): { Player }
	local result = {}
	for _, player in room.members do
		if connected(player) then
			table.insert(result, player)
		end
	end
	return result
end

function RoomQueue.setCountdown(room, seconds)
	room.countdown = seconds
end

function RoomQueue.setBusy(value: boolean)
	busy = value
end

-- Fixa os jogadores da sala para a partida e os devolve.
function RoomQueue.lock(room): { Player }
	local players = RoomQueue.members(room)
	room.locked = true
	room.countdown = nil
	room.members = table.clone(players)
	for _, player in players do
		lockedPlayers[player] = true
		player:SetAttribute("FilaTexto", nil)
	end
	return players
end

function RoomQueue.release(room)
	for _, player in room.members do
		lockedPlayers[player] = nil
	end
	table.clear(lockedPlayers)
	room.locked = false
	room.members = {}
	room.countdown = nil
	room.since = os.clock()
end

return RoomQueue
