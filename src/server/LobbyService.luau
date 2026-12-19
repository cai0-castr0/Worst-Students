--!nonstrict
-- Constrói o lobby (piso, paredes, cartaz e quadrados de sala). Pode ser chamado mais de uma vez.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local LobbyService = {}
local CENTER_Z = 75
local PAD_Z = 88

local function makePart(parent, name, size, position, color)
	local part = parent:FindFirstChild(name)
	if not part then
		part = Instance.new("Part")
		part.Name = name
		part.Parent = parent
	end
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

local function signText(part, text, size)
	local gui = part:FindFirstChild("Texto") or Instance.new("SurfaceGui")
	gui.Name = "Texto"
	gui.Face = Enum.NormalId.Front
	gui.Parent = part
	local label = gui:FindFirstChild("Rotulo") or Instance.new("TextLabel")
	label.Name = "Rotulo"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.TextSize = size
	label.Parent = gui
end

function LobbyService.spawnPosition(): Vector3
	local random = Random.new()
	return Vector3.new(random:NextNumber(-15, 15), 4, CENTER_Z + random:NextNumber(-6, 4))
end

-- Enfeites do lobby: piso xadrez, rodapé colorido, plantas e o quadro com as aulas do dia.
local function decorate(lobby)
	local decor = lobby:FindFirstChild("Decoracao") or Instance.new("Folder")
	decor.Name = "Decoracao"
	decor.Parent = lobby
	local light, dark = Color3.fromRGB(122, 184, 188), Color3.fromRGB(92, 150, 158)
	for column = 0, 15 do
		for row = 0, 8 do
			local tile = makePart(
				decor,
				`Piso_{column}_{row}`,
				Vector3.new(5, 0.1, 5),
				Vector3.new(-37.5 + column * 5, 1.02, CENTER_Z - 20 + row * 5),
				if (column + row) % 2 == 0 then light else dark
			)
			tile.CanCollide = false
		end
	end
	local stripe = Color3.fromRGB(240, 120, 70)
	makePart(decor, "RodapeFundo", Vector3.new(80, 1.2, 0.3), Vector3.new(0, 1.6, CENTER_Z + 22.8), stripe).CanCollide = false
	makePart(decor, "RodapeFrente", Vector3.new(80, 1.2, 0.3), Vector3.new(0, 1.6, CENTER_Z - 22.8), stripe).CanCollide = false
	for index, spot in { { -36, 20 }, { 36, 20 }, { -36, -20 }, { 36, -20 } } do
		local pot = makePart(decor, `Vaso{index}`, Vector3.new(3, 3, 3), Vector3.new(spot[1], 2.5, CENTER_Z + spot[2]), Color3.fromRGB(190, 100, 70))
		pot.Material = Enum.Material.Concrete
		local leaves = makePart(decor, `Planta{index}`, Vector3.new(5, 5, 5), Vector3.new(spot[1], 6, CENTER_Z + spot[2]), Color3.fromRGB(70, 150, 80))
		leaves.Shape = Enum.PartType.Ball
		leaves.Material = Enum.Material.Grass
	end
	local board = makePart(decor, "QuadroAulas", Vector3.new(0.4, 12, 26), Vector3.new(-39.8, 9, CENTER_Z), Color3.fromRGB(38, 70, 62))
	board.CanCollide = false
	local gui = board:FindFirstChild("Texto") or Instance.new("SurfaceGui")
	gui.Name = "Texto"
	gui.Face = Enum.NormalId.Right
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.Parent = board
	local label = gui:FindFirstChild("Rotulo") or Instance.new("TextLabel")
	label.Name = "Rotulo"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(250, 244, 220)
	label.Font = Enum.Font.Cartoon
	label.TextScaled = true
	label.Text = "AULAS DE HOJE\n1. Sala de aula\n2. Ginásio\n3. Laboratório\n4. Refeitório\nFaça bagunça sem ser pego!"
	label.Parent = gui
end

function LobbyService.build(): Model
	local lobby = Workspace:FindFirstChild("Lobby")
	if not lobby then
		lobby = Instance.new("Model")
		lobby.Name = "Lobby"
		lobby.Parent = Workspace
	end
	makePart(lobby, "Piso", Vector3.new(80, 1, 46), Vector3.new(0, 0.5, CENTER_Z), Color3.fromRGB(102, 164, 169))
	local walls = lobby:FindFirstChild("Paredes") or Instance.new("Folder")
	walls.Name = "Paredes"
	walls.Parent = lobby
	local wallColor = Color3.fromRGB(243, 217, 161)
	makePart(walls, "Fundo", Vector3.new(82, 16, 1), Vector3.new(0, 9, CENTER_Z + 23.5), wallColor)
	makePart(walls, "Frente", Vector3.new(82, 16, 1), Vector3.new(0, 9, CENTER_Z - 23.5), wallColor)
	makePart(walls, "Esquerda", Vector3.new(1, 16, 48), Vector3.new(-40.5, 9, CENTER_Z), wallColor)
	makePart(walls, "Direita", Vector3.new(1, 16, 48), Vector3.new(40.5, 9, CENTER_Z), wallColor)
	local sign = makePart(
		walls,
		"Cartaz",
		Vector3.new(36, 7, 0.4),
		Vector3.new(0, 12, CENTER_Z + 22.8),
		Color3.fromRGB(28, 39, 52)
	)
	signText(sign, "WORST STUDENTS", 40)
	if not lobby:FindFirstChildWhichIsA("SpawnLocation") then
		local spawn = Instance.new("SpawnLocation")
		spawn.Name = "Spawn"
		spawn.Size = Vector3.new(12, 1, 12)
		spawn.Position = Vector3.new(0, 1.1, CENTER_Z)
		spawn.Anchored = true
		spawn.Neutral = true
		spawn.Parent = lobby
	end
	local benches = lobby:FindFirstChild("Bancos") or Instance.new("Folder")
	benches.Name = "Bancos"
	benches.Parent = lobby
	for index, x in { -30, -10, 10, 30 } do
		makePart(
			benches,
			`Banco{index}`,
			Vector3.new(8, 1.2, 2),
			Vector3.new(x, 1.6, CENTER_Z - 19),
			Color3.fromRGB(146, 92, 56)
		)
	end

	decorate(lobby)
	local pads = lobby:FindFirstChild("Salas") or Instance.new("Folder")
	pads.Name = "Salas"
	pads.Parent = lobby
	local count = #Config.ROOMS
	for index, room in Config.ROOMS do
		local x = (index - (count + 1) / 2) * 16
		local pad = makePart(pads, `Sala_{index}`, Vector3.new(12, 0.4, 12), Vector3.new(x, 1.2, PAD_Z), room.Color)
		pad.Material = Enum.Material.Neon
		pad:SetAttribute("Sala", room.Name)
		pad:SetAttribute("Tamanho", room.Size)
		local post = makePart(pads, `Cartaz_{index}`, Vector3.new(1, 1, 1), Vector3.new(x, 10, PAD_Z), room.Color)
		post.Transparency = 1
		post.CanCollide = false
		post.CanQuery = false
		local board = post:FindFirstChild("Painel") or Instance.new("BillboardGui")
		board.Name = "Painel"
		board.Size = UDim2.fromOffset(240, 110)
		board.MaxDistance = 140
		board.LightInfluence = 0
		board.Parent = post
		local text = board:FindFirstChild("Texto") or Instance.new("TextLabel")
		text.Name = "Texto"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundColor3 = Color3.fromRGB(28, 39, 52)
		text.BackgroundTransparency = 0.25
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Font = Enum.Font.GothamBold
		text.TextScaled = true
		text.Text = room.Name
		text.Parent = board
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, 10)
		round.Parent = text
	end
	return lobby
end

return LobbyService
