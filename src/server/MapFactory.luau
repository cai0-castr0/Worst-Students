--!nonstrict
-- Mapas gerados no código com a mesma estrutura da sala de aula (Spawns, Lousa, Carteiras,
-- MesaProfessor, PontosExclusivos). Substitua por mapas feitos à mão em ServerStorage/Maps
-- com os mesmos nomes quando a arte final estiver pronta.
local MapFactory = {}

local function part(parent, name, size, position, color)
	local result = Instance.new("Part")
	result.Name = name
	result.Size = size
	result.Position = position
	result.Color = color
	result.Anchored = true
	result.TopSurface = Enum.SurfaceType.Smooth
	result.BottomSurface = Enum.SurfaceType.Smooth
	result.Parent = parent
	return result
end

local function marker(parent, name, position)
	local result = part(parent, name, Vector3.new(2, 1, 2), position, Color3.new(1, 1, 1))
	result.Transparency = 1
	result.CanCollide = false
	result.CanQuery = false
	return result
end

local SPECS = {
	{
		Name = "Laboratorio",
		HalfW = 28,
		HalfD = 22,
		Floor = Color3.fromRGB(200, 214, 220),
		Wall = Color3.fromRGB(225, 236, 240),
		Furniture = Color3.fromRGB(70, 110, 130),
		Seat = Color3.fromRGB(240, 170, 60),
		TableSize = Vector3.new(5, 0.4, 2.8),
		Tables = {
			{ -21, -4 }, { -7, -4 }, { 7, -4 }, { 21, -4 },
			{ -21, 6 }, { -7, 6 }, { 7, 6 }, { 21, 6 },
		},
		Students = {
			{ -14, 1 }, { 0, 1 }, { 14, 1 }, { -14, 11 }, { 0, 11 }, { 14, 11 },
		},
		Extras = {
			{ Name = "Bancada_Misturar", Task = "Misturar", Size = Vector3.new(6, 3, 3), Position = Vector3.new(-20, 1.5, 12), Color = Color3.fromRGB(110, 190, 120) },
			{ Name = "Bancada_Microscopio", Task = "Microscopio", Size = Vector3.new(5, 3, 3), Position = Vector3.new(10, 1.5, 14), Color = Color3.fromRGB(150, 130, 210) },
		},
	},
	{
		Name = "Refeitorio",
		HalfW = 32,
		HalfD = 22,
		Floor = Color3.fromRGB(226, 196, 150),
		Wall = Color3.fromRGB(250, 226, 190),
		Furniture = Color3.fromRGB(176, 120, 76),
		Seat = Color3.fromRGB(205, 80, 70),
		TableSize = Vector3.new(12, 0.4, 3.5),
		Tables = {
			{ -16, -6 }, { -16, 4 }, { -16, 14 },
			{ 16, -6 }, { 16, 4 }, { 16, 14 },
		},
		Students = {
			{ -4, -2 }, { 4, -2 }, { -4, 6 }, { 4, 6 }, { -4, 14 }, { 4, 14 },
		},
		Extras = {
			{ Name = "Balcao_RoubarMerenda", Task = "RoubarMerenda", Size = Vector3.new(14, 4, 3), Position = Vector3.new(-12, 2, 18), Color = Color3.fromRGB(120, 120, 130) },
			{ Name = "Mesa_GuerraDeComida", Task = "GuerraDeComida", Size = Vector3.new(8, 3, 3), Position = Vector3.new(-27, 1.5, -10), Color = Color3.fromRGB(230, 150, 70) },
		},
	},
}

function MapFactory.specs()
	return SPECS
end

function MapFactory.build(spec)
	local model = Instance.new("Model")
	model.Name = spec.Name
	local halfW, halfD = spec.HalfW, spec.HalfD
	part(model, "Piso", Vector3.new(halfW * 2, 1, halfD * 2), Vector3.new(0, 0.5, 0), spec.Floor)
	part(model, "Frente", Vector3.new(halfW * 2, 14, 1), Vector3.new(0, 7.5, -halfD + 0.5), spec.Wall)
	part(model, "Fundo", Vector3.new(halfW * 2, 14, 1), Vector3.new(0, 7.5, halfD - 0.5), spec.Wall)
	part(model, "Esquerda", Vector3.new(1, 14, halfD * 2), Vector3.new(-halfW + 0.5, 7.5, 0), spec.Wall)
	part(model, "Direita", Vector3.new(1, 14, halfD * 2), Vector3.new(halfW - 0.5, 7.5, 0), spec.Wall)
	part(model, "Lousa", Vector3.new(19, 7, 0.5), Vector3.new(0, 9, -halfD + 1.3), Color3.fromRGB(38, 95, 78))
	part(model, "MesaProfessor", Vector3.new(8, 3, 3), Vector3.new(0, 2.5, -halfD + 7), Color3.fromRGB(146, 92, 56))

	local desks = Instance.new("Folder")
	desks.Name = "Carteiras"
	desks.Parent = model
	for index, position in spec.Tables do
		local x, z = position[1], position[2]
		local desk = Instance.new("Model")
		desk.Name = `Carteira_{index}`
		desk.Parent = desks
		part(desk, "Tampo", spec.TableSize, Vector3.new(x, 3.7, z), spec.Furniture)
		part(desk, "Base", Vector3.new(spec.TableSize.X - 0.6, 2.6, 0.5), Vector3.new(x, 2.3, z), spec.Furniture)
		part(desk, "Assento", Vector3.new(2.5, 0.3, 2.1), Vector3.new(x, 2.5, z + 3.3), spec.Seat)
		part(desk, "Encosto", Vector3.new(2.5, 2, 0.25), Vector3.new(x, 3.5, z + 4.25), spec.Seat)
	end

	local extras = Instance.new("Folder")
	extras.Name = "PontosExclusivos"
	extras.Parent = model
	for _, extra in spec.Extras do
		local point = part(extras, extra.Name, extra.Size, extra.Position, extra.Color)
		point:SetAttribute("Tarefa", extra.Task)
	end

	local spawns = Instance.new("Folder")
	spawns.Name = "Spawns"
	spawns.Parent = model
	marker(spawns, "Professor", Vector3.new(0, 4, -halfD + 4))
	for index, position in spec.Students do
		marker(spawns, `Aluno{index}`, Vector3.new(position[1], 4, position[2]))
	end
	return model
end

-- ---------------------------------------------------------------------------
-- Sala de aula original (mesma geometria do mapa feito à mão que estava só no place).
-- Usada quando ServerStorage.Maps.SalaDeAula não existe.
-- ---------------------------------------------------------------------------
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function solid(parent, name, size, position, color, material)
	local result = part(parent, name, size, position, color)
	if material then
		result.Material = material
	end
	return result
end

local function folder(parent, className, name)
	local result = Instance.new(className)
	result.Name = name
	result.Parent = parent
	return result
end

function MapFactory.buildSalaDeAula()
	local model = Instance.new("Model")
	model.Name = "SalaDeAula"
	local frame = folder(model, "Model", "Estrutura")
	local wall, wallSide = rgb(249, 225, 174), rgb(243, 217, 161)
	solid(frame, "Piso", Vector3.new(48, 1, 40), Vector3.new(0, 0.5, 0), rgb(218, 185, 130), Enum.Material.WoodPlanks)
	local smooth = Enum.Material.SmoothPlastic
	solid(frame, "ParedeFrente", Vector3.new(48, 14, 1), Vector3.new(0, 7.5, -19.5), wall, smooth)
	solid(frame, "ParedeEsquerda", Vector3.new(1, 14, 40), Vector3.new(-23.5, 7.5, 0), wallSide, smooth)
	solid(frame, "ParedeDireita", Vector3.new(1, 14, 40), Vector3.new(23.5, 7.5, 0), wallSide, smooth)
	solid(frame, "ParedeFundoEsquerda", Vector3.new(18, 14, 1), Vector3.new(-15, 7.5, 19.5), wall, smooth)
	solid(frame, "ParedeFundoDireita", Vector3.new(24, 14, 1), Vector3.new(12, 7.5, 19.5), wall, smooth)
	solid(frame, "MolduraPorta", Vector3.new(6, 4, 1), Vector3.new(-3, 12.5, 19.5), wall, smooth)
	local stripe = rgb(91, 160, 164)
	solid(frame, "FaixaFrente", Vector3.new(48, 1, 0.2), Vector3.new(0, 3, -18.94), stripe, smooth)
	solid(frame, "FaixaEsquerda", Vector3.new(0.2, 1, 39), Vector3.new(-22.94, 3, 0), stripe, smooth)
	solid(frame, "FaixaDireita", Vector3.new(0.2, 1, 39), Vector3.new(22.94, 3, 0), stripe, smooth)

	local board = folder(model, "Model", "Quadro")
	solid(board, "Moldura", Vector3.new(20, 8, 0.5), Vector3.new(0, 9, -18.8), rgb(132, 83, 48), Enum.Material.Wood)
	solid(board, "Lousa", Vector3.new(19, 7, 0.2), Vector3.new(0, 9, -18.48), rgb(38, 95, 78), smooth)
	solid(board, "Aparador", Vector3.new(20, 0.25, 1), Vector3.new(0, 5, -18.3), rgb(195, 152, 93), Enum.Material.Wood)
	solid(board, "GizBranco", Vector3.new(0.9, 0.16, 0.16), Vector3.new(-5, 5.25, -18.2), rgb(245, 245, 238), smooth)

	local teacherDesk = folder(model, "Model", "MesaDoProfessor")
	solid(teacherDesk, "Tampo", Vector3.new(8, 0.5, 3.5), Vector3.new(0, 4, -13.8), rgb(146, 92, 56), Enum.Material.Wood)
	for _, x in { -3.3, 3.3 } do
		for _, z in { -15.1, -12.5 } do
			solid(teacherDesk, "Pe", Vector3.new(0.4, 3, 0.4), Vector3.new(x, 2.5, z), rgb(104, 68, 49), smooth)
		end
	end
	solid(teacherDesk, "Livro", Vector3.new(2, 0.2, 1.3), Vector3.new(-1, 4.36, -13.8), rgb(195, 73, 65), smooth)

	local desks = folder(model, "Folder", "Carteiras")
	for row = 1, 3 do
		for col = 1, 3 do
			MapFactory.desk(desks, `Carteira_{row}_{col}`, (col - 2) * 12, -5 + (row - 1) * 8)
		end
	end

	local windows = folder(model, "Model", "Janelas")
	local trim = rgb(240, 238, 222)
	for _, z in { -11, 1, 13 } do
		for _, side in { -1, 1 } do
			solid(windows, "MolduraJanela", Vector3.new(0.25, 5.5, 7), Vector3.new(side * 22.92, 9, z), trim, smooth)
			local glass = solid(windows, "Vidro", Vector3.new(0.3, 4.5, 6), Vector3.new(side * 22.851, 9, z), rgb(143, 207, 222), Enum.Material.Glass)
			glass.Transparency = 0.4
			solid(windows, "Divisoria", Vector3.new(0.35, 4.5, 0.2), Vector3.new(side * 22.828, 9, z), trim, smooth)
		end
	end

	local decor = folder(model, "Model", "Decoracao")
	solid(decor, "Tapete", Vector3.new(8, 0.08, 3), Vector3.new(-15, 1.05, -13), rgb(215, 112, 96), Enum.Material.Fabric)
	solid(decor, "Armario", Vector3.new(5, 5, 2), Vector3.new(19, 3.5, -14), rgb(103, 161, 155), Enum.Material.Wood)
	solid(decor, "TopoArmario", Vector3.new(5.4, 0.3, 2.3), Vector3.new(19, 6.15, -14), rgb(219, 189, 139), Enum.Material.Wood)
	solid(decor, "Lixeira", Vector3.new(2, 2.4, 2), Vector3.new(-19, 2.2, -14), rgb(87, 126, 135), Enum.Material.Metal)

	local spawns = folder(model, "Folder", "Spawns")
	marker(spawns, "Professor", Vector3.new(0, 4, -16))
	for index = 1, 6 do
		local col = (index - 1) % 3
		local row = math.floor((index - 1) / 3)
		marker(spawns, `Aluno{index}`, Vector3.new((col - 1) * 12, 4, -1.5 + row * 8))
	end
	marker(model, "Diretoria", Vector3.new(0, 4, 34))
	return model
end

-- Carteira com cadeira (Tampo, Assento e Encosto) centrada em x, z; o aluno senta em z + 3.3.
function MapFactory.desk(parent, name, x, z)
	local desk = folder(parent, "Model", name)
	local metal, blue = rgb(90, 111, 116), rgb(92, 153, 178)
	solid(desk, "Tampo", Vector3.new(5, 0.35, 2.8), Vector3.new(x, 3.7, z), rgb(195, 142, 83), Enum.Material.Wood)
	for _, dx in { -2, 2 } do
		for _, dz in { -1, 1 } do
			solid(desk, "PeMesa", Vector3.new(0.25, 2.6, 0.25), Vector3.new(x + dx, 2.3, z + dz), metal, Enum.Material.Metal)
		end
	end
	solid(desk, "Assento", Vector3.new(2.5, 0.3, 2.1), Vector3.new(x, 2.5, z + 3.3), blue, Enum.Material.SmoothPlastic)
	solid(desk, "Encosto", Vector3.new(2.5, 2, 0.25), Vector3.new(x, 3.5, z + 4.25), blue, Enum.Material.SmoothPlastic)
	for _, dx in { -0.9, 0.9 } do
		for _, dz in { 2.6, 4 } do
			solid(desk, "PeCadeira", Vector3.new(0.2, 1.4, 0.2), Vector3.new(x + dx, 1.7, z + dz), metal, Enum.Material.Metal)
		end
	end
	return desk
end

-- ---------------------------------------------------------------------------
-- Escola grande (3.10): sala de aula, biblioteca, banheiro, corredor, pátio e diretoria.
-- Ocupa x de -80 a 80 e z de -48 a 48 (o lobby fica em z > 51).
-- ---------------------------------------------------------------------------
local WALL_HEIGHT = 14

-- Parede reta entre (x1, z1) e (x2, z2) com vãos de porta; cada vão é { de, ate } ao longo do eixo.
local function wallWithGaps(parent, name, x1, z1, x2, z2, gaps, color)
	local alongX = z1 == z2
	local from, to = if alongX then x1 else z1, if alongX then x2 else z2
	local fixed = if alongX then z1 else x1
	local cuts = { from }
	for _, gap in gaps or {} do
		table.insert(cuts, gap[1])
		table.insert(cuts, gap[2])
	end
	table.insert(cuts, to)
	local function place(label, a, b, y, height)
		if b - a < 0.1 then
			return
		end
		local center, length = (a + b) / 2, b - a
		local size = if alongX then Vector3.new(length, height, 1) else Vector3.new(1, height, length)
		local position = if alongX then Vector3.new(center, y, fixed) else Vector3.new(fixed, y, center)
		solid(parent, label, size, position, color, Enum.Material.SmoothPlastic)
	end
	for index = 1, #cuts, 2 do
		place(`{name}_{(index + 1) / 2}`, cuts[index], cuts[index + 1], 1 + WALL_HEIGHT / 2, WALL_HEIGHT)
	end
	for gapIndex, gap in gaps or {} do
		-- Verga acima da porta (altura livre de 10).
		place(`{name}_Verga{gapIndex}`, gap[1], gap[2], 1 + 10 + (WALL_HEIGHT - 10) / 2, WALL_HEIGHT - 10)
	end
end

local function taskPoint(parent, name, size, position, color, taskName, material)
	local point = solid(parent, name, size, position, color, material)
	point:SetAttribute("Tarefa", taskName)
	return point
end

function MapFactory.buildEscola()
	local model = Instance.new("Model")
	model.Name = "Escola"
	local floors = folder(model, "Model", "Pisos")
	local walls = folder(model, "Model", "Paredes")
	local exclusives = folder(model, "Folder", "PontosExclusivos")
	local smooth = Enum.Material.SmoothPlastic
	local paint = rgb(240, 228, 196)
	local paintSide = rgb(226, 208, 170)

	-- Pisos por ambiente (topo em y = 1).
	solid(floors, "PisoSala", Vector3.new(56, 1, 40), Vector3.new(-52, 0.5, -28), rgb(218, 185, 130), Enum.Material.WoodPlanks)
	solid(floors, "PisoBiblioteca", Vector3.new(56, 1, 40), Vector3.new(4, 0.5, -28), rgb(140, 96, 100), Enum.Material.Fabric)
	solid(floors, "PisoBanheiro", Vector3.new(48, 1, 40), Vector3.new(56, 0.5, -28), rgb(196, 224, 232), smooth)
	solid(floors, "PisoCorredor", Vector3.new(160, 1, 16), Vector3.new(0, 0.5, 0), rgb(214, 214, 206), smooth)
	solid(floors, "PisoPatio", Vector3.new(120, 1, 40), Vector3.new(-20, 0.5, 28), rgb(108, 164, 96), Enum.Material.Grass)
	solid(floors, "Quadra", Vector3.new(36, 0.1, 24), Vector3.new(10, 1.05, 30), rgb(190, 122, 80), smooth).CanCollide = false
	solid(model, "PisoDiretoria", Vector3.new(40, 1, 40), Vector3.new(60, 0.5, 28), rgb(120, 96, 80), Enum.Material.Fabric)

	-- Paredes externas e internas (vãos de porta de 8 studs).
	wallWithGaps(walls, "ExtNorte", -80, -48, 80, -48, nil, paint)
	wallWithGaps(walls, "ExtSul", -80, 48, 80, 48, nil, paint)
	wallWithGaps(walls, "ExtOeste", -80, -48, -80, 48, nil, paintSide)
	wallWithGaps(walls, "ExtLeste", 80, -48, 80, 48, nil, paintSide)
	wallWithGaps(walls, "SalasSul", -80, -8, 80, -8, { { -56, -48 }, { 0, 8 }, { 52, 60 } }, paint)
	wallWithGaps(walls, "PatioNorte", -80, 8, 80, 8, { { -50, -30 }, { 56, 64 } }, paint)
	wallWithGaps(walls, "SalaBiblioteca", -24, -48, -24, -8, { { -24, -16 } }, paintSide)
	wallWithGaps(walls, "BibliotecaBanheiro", 32, -48, 32, -8, nil, paintSide)
	wallWithGaps(walls, "PatioDiretoria", 40, 8, 40, 48, nil, paintSide)

	-- Sala de aula (x -80..-24, z -48..-8): quadro na parede norte, 8 carteiras.
	local board = folder(model, "Model", "Quadro")
	solid(board, "Moldura", Vector3.new(20, 8, 0.5), Vector3.new(-52, 9, -47.2), rgb(132, 83, 48), Enum.Material.Wood)
	solid(board, "Lousa", Vector3.new(19, 7, 0.2), Vector3.new(-52, 9, -46.88), rgb(38, 95, 78), smooth)
	solid(board, "Aparador", Vector3.new(20, 0.25, 1), Vector3.new(-52, 5, -46.7), rgb(195, 152, 93), Enum.Material.Wood)
	local teacherDesk = folder(model, "Model", "MesaDoProfessor")
	solid(teacherDesk, "Tampo", Vector3.new(8, 0.5, 3.5), Vector3.new(-38, 4, -42), rgb(146, 92, 56), Enum.Material.Wood)
	for _, x in { -41.3, -34.7 } do
		for _, z in { -43.3, -40.7 } do
			solid(teacherDesk, "Pe", Vector3.new(0.4, 3, 0.4), Vector3.new(x, 2.5, z), rgb(104, 68, 49), smooth)
		end
	end
	local desks = folder(model, "Folder", "Carteiras")
	local index = 0
	for _, z in { -32, -22 } do
		for _, x in { -70, -58, -46, -34 } do
			index += 1
			MapFactory.desk(desks, `Carteira_{index}`, x, z)
		end
	end

	-- Biblioteca (x -24..32, z -48..-8): estantes formam corredores e esconderijos.
	local shelves = folder(model, "Model", "Estantes")
	for _, x in { -12, 18 } do
		for _, z in { -40, -28, -16 } do
			local shelf = solid(shelves, "Estante", Vector3.new(12, 9, 2), Vector3.new(x, 5.5, z), rgb(120, 78, 50), Enum.Material.Wood)
			shelf.Name = `Estante_{x}_{z}`
			shelf:SetAttribute("Esconderijo", true)
			shelf:SetAttribute("EsconderijoTexto", "Esconder-se atrás da estante")
			solid(shelves, `Livros_{x}_{z}`, Vector3.new(11, 1.4, 2.1), Vector3.new(x, 7, z), rgb(70, 110, 150), smooth)
		end
	end
	for _, x in { 0, 8 } do
		solid(shelves, `MesaLeitura_{x}`, Vector3.new(4, 0.4, 6), Vector3.new(x, 3.2, -30), rgb(170, 130, 90), Enum.Material.Wood)
	end
	taskPoint(exclusives, "Carrinho_DerrubarLivros", Vector3.new(7, 3.4, 3), Vector3.new(4, 2.7, -44), rgb(190, 140, 60), "DerrubarLivros", Enum.Material.Wood)

	-- Banheiro (x 32..80, z -48..-8): boxes com divisórias e uma pia comprida.
	local bath = folder(model, "Model", "Banheiro")
	for _, x in { 38, 46, 54, 62, 70 } do
		local divider = solid(bath, `Divisoria_{x}`, Vector3.new(0.5, 7, 8), Vector3.new(x, 4.5, -43), rgb(150, 190, 200), smooth)
		divider:SetAttribute("Esconderijo", true)
		divider:SetAttribute("EsconderijoTexto", "Esconder-se no box")
	end
	solid(bath, "Bancada", Vector3.new(3, 3, 22), Vector3.new(77, 2.5, -22), rgb(230, 230, 235), smooth)
	taskPoint(exclusives, "Pia_EntuparPia", Vector3.new(4, 3.4, 9), Vector3.new(74.5, 2.7, -22), rgb(90, 150, 200), "EntuparPia", smooth)

	-- Corredor (z -8..8): armários nas duas paredes.
	local lockers = folder(model, "Model", "Armarios")
	local function blocked(x, gaps)
		for _, gap in gaps do
			if x + 3.5 > gap[1] and x - 3.5 < gap[2] then
				return true
			end
		end
		return false
	end
	local northDoors = { { -56, -48 }, { 0, 8 }, { 52, 60 }, { -24, -16 } }
	local southDoors = { { -50, -30 }, { 56, 64 } }
	for locker = 1, 12 do
		local x = -76 + (locker - 1) * 14
		local color = rgb(80 + (locker % 3) * 30, 120, 150)
		if not blocked(x, northDoors) then
			solid(lockers, `ArmarioN_{locker}`, Vector3.new(5, 7, 1.5), Vector3.new(x, 4.5, -6.9), color, Enum.Material.Metal)
		end
		if not blocked(x, southDoors) then
			solid(lockers, `ArmarioS_{locker}`, Vector3.new(5, 7, 1.5), Vector3.new(x, 4.5, 6.9), color, Enum.Material.Metal)
		end
	end

	-- Pátio (x -80..40, z 8..48): bancos, árvores, quadra e bola.
	local yard = folder(model, "Model", "Patio")
	for _, x in { -60, -20 } do
		solid(yard, `Banco_{x}`, Vector3.new(8, 1, 2), Vector3.new(x, 2, 14), rgb(140, 100, 70), Enum.Material.Wood)
	end
	for _, spot in { { -64, 38 }, { -36, 42 }, { -10, 16 } } do
		local trunk = solid(yard, "Tronco", Vector3.new(2, 8, 2), Vector3.new(spot[1], 5, spot[2]), rgb(110, 76, 50), Enum.Material.Wood)
		trunk:SetAttribute("Esconderijo", true)
		trunk:SetAttribute("EsconderijoTexto", "Esconder-se atrás da árvore")
		local leaves = solid(yard, "Copa", Vector3.new(11, 11, 11), Vector3.new(spot[1], 12, spot[2]), rgb(70, 130, 70), Enum.Material.Grass)
		leaves.Shape = Enum.PartType.Ball
	end
	solid(yard, "PosteCesta", Vector3.new(1, 12, 1), Vector3.new(28, 7, 42), rgb(190, 190, 195), Enum.Material.Metal)
	solid(yard, "Tabela", Vector3.new(6, 4, 0.4), Vector3.new(28, 12, 41), rgb(240, 240, 240), smooth)
	local ball = taskPoint(exclusives, "Bola_ChutarBola", Vector3.new(4, 4, 4), Vector3.new(6, 3, 30), rgb(224, 120, 40), "ChutarBola", smooth)
	ball.Shape = Enum.PartType.Ball

	-- Diretoria (x 40..80, z 8..48).
	local office = folder(model, "Model", "SalaDaDiretoria")
	solid(office, "Mesa", Vector3.new(10, 0.5, 4), Vector3.new(60, 4, 42), rgb(100, 70, 50), Enum.Material.Wood)
	for _, x in { 56.5, 63.5 } do
		solid(office, "Pe", Vector3.new(0.5, 3, 0.5), Vector3.new(x, 2.5, 42), rgb(80, 56, 40), smooth)
	end
	solid(office, "Sofa", Vector3.new(10, 2, 3), Vector3.new(60, 2, 15), rgb(150, 60, 60), Enum.Material.Fabric)

	-- Pontos de partida, entrada do professor, patrulha e castigo.
	local spawns = folder(model, "Folder", "Spawns")
	marker(spawns, "Professor", Vector3.new(-52, 4, -42))
	for number, position in { { -70, -26 }, { -58, -26 }, { -46, -26 }, { -34, -26 }, { -70, -14 }, { -34, -14 } } do
		marker(spawns, `Aluno{number}`, Vector3.new(position[1], 4, position[2]))
	end
	marker(model, "Entrada", Vector3.new(-52, 4, 3))
	marker(model, "Diretoria", Vector3.new(60, 4, 30))
	local patrol = folder(model, "Folder", "Patrulha")
	for number, position in {
		{ -52, -20 }, { 4, -34 }, { 4, -14 }, { 56, -24 }, { -40, 0 }, { 0, 0 }, { 50, 0 },
		{ -40, 30 }, { -10, 36 }, { 20, 26 },
	} do
		marker(patrol, `Ponto{number}`, Vector3.new(position[1], 3, position[2]))
	end
	-- Alunos do ambiente: pontos de passeio e quantidade (decoração, sem papel na partida).
	model:SetAttribute("AlunosAmbiente", 8)
	local ambient = folder(model, "Folder", "Ambiente")
	for number, position in {
		{ -60, -20 }, { -30, -20 }, { -20, 0 }, { 30, 0 }, { 70, 0 }, { -40, 30 }, { -10, 36 }, { 20, 26 },
		{ 4, -34 }, { 56, -24 }, { 50, 0 }, { 0, 0 }, { -52, -20 }, { 4, -14 },
	} do
		marker(ambient, `Ponto${number}`, Vector3.new(position[1], 3, position[2]))
	end
	return model
end

function MapFactory.custom()
	return { Escola = MapFactory.buildEscola }
end

return MapFactory
