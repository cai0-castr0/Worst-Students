--!nonstrict
-- Constrói o lobby (piso, paredes, cartaz e quadrados de sala). Pode ser chamado mais de uma vez.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local LobbyService = {}
local CENTER_Z = 75
local PAD_Z = 88
local PALETTE = {
	Ink = Color3.fromRGB(25, 44, 47),
	Teal = Color3.fromRGB(47, 105, 104),
	Cream = Color3.fromRGB(238, 222, 185),
	Gold = Color3.fromRGB(244, 178, 62),
	Walnut = Color3.fromRGB(137, 87, 56),
}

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

local function signText(part, text)
	local gui = part:FindFirstChild("Texto") or Instance.new("SurfaceGui")
	gui.Name = "Texto"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = part
	local label = gui:FindFirstChild("Rotulo") or Instance.new("TextLabel")
	label.Name = "Rotulo"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.9, 0.76)
	label.BackgroundTransparency = 1
	label.TextColor3 = PALETTE.Gold
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
end

function LobbyService.spawnPosition(): Vector3
	local random = Random.new()
	return Vector3.new(random:NextNumber(-15, 15), 4, CENTER_Z + random:NextNumber(-6, 4))
end

local function model(parent, name)
	local result = Instance.new("Model")
	result.Name = name
	result.Parent = parent
	return result
end

local function prop(parent, name, size, position, color, material)
	local part = makePart(parent, name, size, position, color)
	part.Material = material or Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function buildFurniture(lobby)
	if lobby:FindFirstChild("CenarioVisual") then
		return
	end
	local art = model(lobby, "CenarioVisual")
	local backZ = CENTER_Z + 22.5
	local frameZ = backZ + 0.35
	local wallMetal = Color3.fromRGB(129, 164, 158)
	local glass = Color3.fromRGB(109, 167, 177)
	local wood = Color3.fromRGB(185, 128, 76)
	local titleFrame = model(art, "MolduraLetreiro")
	prop(titleFrame, "Madeira", Vector3.new(38, 8.25, 0.45), Vector3.new(0, 12, frameZ), PALETTE.Walnut, Enum.Material.Wood)
	prop(titleFrame, "Filete", Vector3.new(34, 0.16, 0.28), Vector3.new(0, 9.15, backZ - 0.15), PALETTE.Gold)
	for side = -1, 1, 2 do
		local x = side * 28
		local window = model(art, if side < 0 then "JanelaEsquerda" else "JanelaDireita")
		prop(window, "Moldura", Vector3.new(14, 7, 0.5), Vector3.new(x, 11.9, frameZ), PALETTE.Ink)
		for index = 1, 3 do
			local paneX = x + (index - 2) * 4.34
			prop(window, `Vidro{index}`, Vector3.new(4.08, 6.12, 0.18), Vector3.new(paneX, 11.9, backZ), glass)
			local reflection = prop(window, `Reflexo{index}`, Vector3.new(0.47, 4.8, 0.08), Vector3.new(paneX, 12.1, backZ - 0.13), Color3.fromRGB(176, 217, 218))
			reflection.Orientation = Vector3.new(0, 0, -21)
		end
		prop(window, "Travessa", Vector3.new(13.4, 0.24, 0.2), Vector3.new(x, 11.3, backZ - 0.16), PALETTE.Ink)
		prop(window, "Peitoril", Vector3.new(14.4, 0.34, 0.92), Vector3.new(x, 8.5, backZ - 0.2), PALETTE.Walnut, Enum.Material.Wood)

		local lockers = model(art, if side < 0 then "ArmariosEsquerdos" else "ArmariosDireitos")
		local lockerZ = CENTER_Z - 21.7
		prop(lockers, "Corpo", Vector3.new(12.5, 7.1, 1.9), Vector3.new(x, 4.6, lockerZ), PALETTE.Ink, Enum.Material.Metal)
		for index = 1, 4 do
			local doorX = x + (index - 2.5) * 3.05
			prop(lockers, `Porta{index}`, Vector3.new(2.85, 6.62, 0.19), Vector3.new(doorX, 4.6, lockerZ + 1), if index % 2 == 0 then PALETTE.Teal else wallMetal, Enum.Material.Metal)
			for slot = 1, 3 do
				prop(lockers, `Ventilacao{index}_{slot}`, Vector3.new(1.5, 0.12, 0.07), Vector3.new(doorX, 6.38 + slot * 0.25, lockerZ + 1.13), PALETTE.Ink)
			end
			prop(lockers, `Puxador{index}`, Vector3.new(0.18, 0.68, 0.23), Vector3.new(doorX + 0.92, 4.55, lockerZ + 1.21), PALETTE.Gold, Enum.Material.Metal)
		end
	end

	local books = model(art, "LivrosDaBiblioteca")
	local bookColors = { PALETTE.Teal, PALETTE.Gold, Color3.fromRGB(187, 94, 76) }
	for index, color in bookColors do
		local position = Vector3.new(-19 + (index - 1) * 0.14, 1.25 + (index - 1) * 0.42, CENTER_Z - 20.8)
		local book = prop(books, `Capa{index}`, Vector3.new(3.25, 0.43, 2.3), position, color)
		book.Orientation = Vector3.new(0, index * 7 - 18, 0)
		local pages = prop(books, `Paginas{index}`, Vector3.new(2.97, 0.29, 2.26), position + Vector3.new(0.08, 0, 0.08), PALETTE.Cream)
		pages.Orientation = book.Orientation
	end

	for index, x in { -30, -10, 10, 30 } do
		local bench = model(art, `EstruturaBanco{index}`)
		for side = -1, 1, 2 do
			prop(bench, `Pe{side}`, Vector3.new(0.52, 1.1, 1.6), Vector3.new(x + side * 2.8, 1.53, CENTER_Z - 19), PALETTE.Ink, Enum.Material.Metal)
		end
		prop(bench, "Encosto", Vector3.new(8, 1.45, 0.3), Vector3.new(x, 3.05, CENTER_Z - 19.9), wood, Enum.Material.WoodPlanks)
	end

	for index, x in { -25, 0, 25 } do
		local fixture = model(art, `Luminaria{index}`)
		local position = Vector3.new(x, 14.4, PAD_Z - 5)
		prop(fixture, "Corpo", Vector3.new(7, 0.35, 1.25), position, PALETTE.Ink, Enum.Material.Metal)
		local diffuser = prop(fixture, "Difusor", Vector3.new(6.5, 0.18, 0.88), position - Vector3.new(0, 0.23, 0), PALETTE.Cream, Enum.Material.Neon)
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Bottom
		light.Color = Color3.fromRGB(255, 234, 189)
		light.Brightness = 0.65
		light.Range = 20
		light.Angle = 95
		light.Parent = diffuser
		for side = -1, 1, 2 do
			prop(fixture, `Haste{side}`, Vector3.new(0.15, 2.4, 0.15), position + Vector3.new(side * 2.65, 1.2, 0), PALETTE.Ink, Enum.Material.Metal)
		end
		prop(fixture, "Viga", Vector3.new(0.65, 0.65, 47), Vector3.new(x, 16.75, CENTER_Z), PALETTE.Teal)
	end
	prop(art, "ForroDasSalas", Vector3.new(80, 0.38, 17), Vector3.new(0, 17.28, CENTER_Z + 14.5), PALETTE.Cream)
end

-- Enfeites do lobby: piso xadrez, rodapé colorido, plantas e o quadro com as aulas do dia.
local function decorate(lobby)
	local decor = lobby:FindFirstChild("Decoracao") or Instance.new("Folder")
	decor.Name = "Decoracao"
	decor.Parent = lobby
	local light, dark = Color3.fromRGB(190, 214, 200), Color3.fromRGB(156, 192, 180)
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
			tile.CanTouch = false
			tile.CanQuery = false
		end
	end
	local stripe = PALETTE.Teal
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
	local wallColor = PALETTE.Cream
	makePart(walls, "Fundo", Vector3.new(82, 16, 1), Vector3.new(0, 9, CENTER_Z + 23.5), wallColor)
	makePart(walls, "Frente", Vector3.new(82, 16, 1), Vector3.new(0, 9, CENTER_Z - 23.5), wallColor)
	makePart(walls, "Esquerda", Vector3.new(1, 16, 48), Vector3.new(-40.5, 9, CENTER_Z), wallColor)
	makePart(walls, "Direita", Vector3.new(1, 16, 48), Vector3.new(40.5, 9, CENTER_Z), wallColor)
	local sign = makePart(
		walls,
		"Cartaz",
		Vector3.new(36, 7, 0.4),
		Vector3.new(0, 12, CENTER_Z + 22.3),
		PALETTE.Ink
	)
	signText(sign, "WORST STUDENTS")
	local spawn = lobby:FindFirstChildWhichIsA("SpawnLocation")
	if not spawn then
		spawn = Instance.new("SpawnLocation")
		spawn.Name = "Spawn"
		spawn.Size = Vector3.new(12, 1, 12)
		spawn.Position = Vector3.new(0, 1.1, CENTER_Z)
		spawn.Anchored = true
		spawn.Neutral = true
		spawn.Parent = lobby
	end
	spawn.Transparency = 1
	spawn.CanCollide = false
	for _, child in spawn:GetChildren() do
		if child:IsA("Decal") then
			child.Transparency = 1
		end
	end
	local benches = lobby:FindFirstChild("Bancos") or Instance.new("Folder")
	benches.Name = "Bancos"
	benches.Parent = lobby
	for index, x in { -30, -10, 10, 30 } do
		local seat = makePart(
			benches,
			`Banco{index}`,
			Vector3.new(8, 0.36, 2),
			Vector3.new(x, 2.02, CENTER_Z - 19),
			PALETTE.Walnut
		)
		seat.Material = Enum.Material.WoodPlanks
	end

	decorate(lobby)
	buildFurniture(lobby)
	local pads = lobby:FindFirstChild("Salas") or Instance.new("Folder")
	pads.Name = "Salas"
	pads.Parent = lobby
	local count = #Config.ROOMS
	for index, room in Config.ROOMS do
		local x = (index - (count + 1) / 2) * 16
		local pad = makePart(pads, `Sala_{index}`, Vector3.new(12, 0.4, 12), Vector3.new(x, 1.2, PAD_Z), room.Color)
		pad.Material = Enum.Material.SmoothPlastic
		pad:SetAttribute("Sala", room.Name)
		pad:SetAttribute("Tamanho", room.Size)
		local post = makePart(pads, `Cartaz_{index}`, Vector3.new(1, 1, 1), Vector3.new(x, 5.7, PAD_Z + 2), room.Color)
		post.Transparency = 1
		post.CanCollide = false
		post.CanQuery = false
		local board = post:FindFirstChild("Painel") or Instance.new("BillboardGui")
		board.Name = "Painel"
		board.Size = UDim2.fromScale(10.5, 3.7)
		board.MaxDistance = 78
		board.LightInfluence = 0
		board.Parent = post
		local text = board:FindFirstChild("Texto") or Instance.new("TextLabel")
		text.Name = "Texto"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundColor3 = PALETTE.Ink
		text.BackgroundTransparency = 0.06
		text.TextColor3 = PALETTE.Cream
		text.Font = Enum.Font.GothamBold
		text.TextScaled = true
		text.Text = room.Name
		text.Parent = board
		local corner = text:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.13, 0)
		corner.Parent = text
		local stroke = text:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = room.Color
		stroke.Thickness = 2
		stroke.Parent = text
		local padding = text:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
		padding.PaddingLeft, padding.PaddingRight = UDim.new(0.06, 0), UDim.new(0.06, 0)
		padding.PaddingTop, padding.PaddingBottom = UDim.new(0.09, 0), UDim.new(0.09, 0)
		padding.Parent = text
	end
	return lobby
end

return LobbyService
