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

-- Cenografia separada das peças de colisão, alcance e visão da partida.
local function detail(parent, name, size, position, color, material)
	local piece = solid(parent, name, size, position, color, material or Enum.Material.SmoothPlastic)
	piece.CanCollide, piece.CanTouch, piece.CanQuery = false, false, false
	piece.CastShadow = false
	return piece
end

local function entranceDoor(parent, x, z, width, roomSide)
	local frame = folder(parent, "Model", "BatenteEntradaProfessor")
	local color = rgb(53, 98, 115)
	for _, side in { -1, 1 } do
		detail(frame, "Batente", Vector3.new(0.27, 9.6, 1.22), Vector3.new(x + side * width / 2, 5.8, z), color)
	end
	detail(frame, "Travessa", Vector3.new(width + 0.3, 0.34, 1.22), Vector3.new(x, 10.58, z), color)
	local door = folder(parent, "Model", "PortaEntradaProfessor")
	local size = width - 0.38
	local hinge = marker(door, "Dobradica", Vector3.new(x - size / 2, 1.07, z))
	hinge.CanTouch = false
	door.PrimaryPart = hinge
	door:SetAttribute("AnguloAberta", -roomSide * 96)
	local teal, rail, window = rgb(66, 134, 147), rgb(42, 101, 115), rgb(164, 215, 224)
	for _, y in { 2.52, 9.54 } do
		detail(door, "Painel", Vector3.new(size, if y < 5 then 2.9 else 1.6, 0.32), Vector3.new(x, y, z), teal, Enum.Material.Wood)
	end
	for _, side in { -1, 1 } do
		detail(door, "Montante", Vector3.new(0.48, 4.72, 0.32), Vector3.new(x + side * (size - 0.48) / 2, 6.37, z), teal, Enum.Material.Wood)
		for _, height in { 4.55, 8.74 } do
			detail(door, "Friso", Vector3.new(size - 0.52, 0.2, 0.06), Vector3.new(x, height, z + side * 0.17), rail)
		end
		detail(door, "Puxador", Vector3.new(0.72, 0.18, 0.23), Vector3.new(x + size / 2 - 0.72, 4.48, z + side * 0.25), rgb(246, 197, 91), Enum.Material.Metal)
	end
	local paneWidth = size - 0.96
	local pane = detail(door, "Visor", Vector3.new(paneWidth, 4.72, 0.1), Vector3.new(x, 6.37, z), window, Enum.Material.Glass)
	pane.Transparency = 0.42
	detail(door, "Divisoria", Vector3.new(0.15, 4.72, 0.32), Vector3.new(x, 6.37, z), rail)
end

local function classroomWindow(parent, x, z, inward, name)
	local group = folder(parent, "Model", name)
	local frame = rgb(230, 236, 220)
	detail(group, "Fundo", Vector3.new(0.12, 4.9, 7.8), Vector3.new(x, 8.8, z), rgb(120, 189, 210))
	detail(group, "FaixaDeLuz", Vector3.new(0.11, 1.2, 7.5), Vector3.new(x + inward * 0.03, 9.8, z), rgb(167, 218, 229))
	for _, offset in { -3.9, 0, 3.9 } do
		detail(group, "Caixilho", Vector3.new(0.24, 5, 0.16), Vector3.new(x + inward * 0.08, 8.8, z + offset), frame)
	end
	for _, offset in { -2.48, 0, 2.48 } do
		detail(group, "Travessa", Vector3.new(0.24, 0.16, 7.95), Vector3.new(x + inward * 0.08, 8.8 + offset, z), frame)
	end
	detail(group, "Peitoril", Vector3.new(0.48, 0.22, 8.05), Vector3.new(x + inward * 0.21, 6.23, z), frame)
end

local function classroomCabinet(parent, x, z, width, height)
	local front = z + 1
	for panel = -1, 1, 2 do
		local center = x + panel * width / 4
		detail(parent, "PortaArmario", Vector3.new(width / 2 - 0.11, height - 0.4, 0.12), Vector3.new(center, 1 + height / 2, front), rgb(65, 135, 128), Enum.Material.Wood)
		detail(parent, "PuxadorArmario", Vector3.new(0.17, 0.62, 0.17), Vector3.new(center - panel * 0.72, 1 + height / 2, front + 0.13), rgb(246, 197, 91), Enum.Material.Metal)
	end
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
	entranceDoor(model, -3, 19.5, 6, -1)
	detail(frame, "Soleira", Vector3.new(6, 0.08, 1.6), Vector3.new(-3, 1.015, 19.45), rgb(86, 122, 126))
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
	for _, z in { -11, 1, 13 } do
		for _, side in { -1, 1 } do
			classroomWindow(windows, side * 22.85, z, -side, "MolduraJanela")
		end
	end

	local decor = folder(model, "Model", "Decoracao")
	solid(decor, "Tapete", Vector3.new(8, 0.08, 3), Vector3.new(-15, 1.05, -13), rgb(215, 112, 96), Enum.Material.Fabric)
	solid(decor, "Armario", Vector3.new(5, 5, 2), Vector3.new(19, 3.5, -14), rgb(103, 161, 155), Enum.Material.Wood)
	classroomCabinet(decor, 19, -14, 5, 5)
	solid(decor, "TopoArmario", Vector3.new(5.4, 0.3, 2.3), Vector3.new(19, 6.15, -14), rgb(219, 189, 139), Enum.Material.Wood)
	solid(decor, "Lixeira", Vector3.new(2, 2.4, 2), Vector3.new(-19, 2.2, -14), rgb(87, 126, 135), Enum.Material.Metal)

	local spawns = folder(model, "Folder", "Spawns")
	marker(spawns, "Professor", Vector3.new(0, 4, -16))
	for index = 1, 6 do
		local col = (index - 1) % 3
		local row = math.floor((index - 1) / 3)
		marker(spawns, `Aluno{index}`, Vector3.new((col - 1) * 12, 4, -1.5 + row * 8))
	end
	marker(model, "Entrada", Vector3.new(-3, 4, 20.2))
	marker(model, "EntradaSala", Vector3.new(-3, 4, 14))
	marker(model, "Diretoria", Vector3.new(0, 4, 34))
	return model
end

-- Carteira com cadeira (Tampo, Assento e Encosto) centrada em x, z; o aluno senta em z + 3.3.
function MapFactory.desk(parent, name, x, z)
	local desk = folder(parent, "Model", name)
	local metal = rgb(72, 94, 106)
	local seats = { rgb(80, 147, 165), rgb(93, 158, 141), rgb(217, 155, 76) }
	local seat = seats[math.floor(math.abs(x + z)) % #seats + 1]
	solid(desk, "Tampo", Vector3.new(5, 0.35, 2.8), Vector3.new(x, 3.7, z), rgb(214, 164, 102), Enum.Material.Wood)
	detail(desk, "BordaTampo", Vector3.new(4.98, 0.13, 0.1), Vector3.new(x, 3.66, z + 1.39), metal)
	for _, dx in { -2, 2 } do
		for _, dz in { -1, 1 } do
			solid(desk, "PeMesa", Vector3.new(0.25, 2.6, 0.25), Vector3.new(x + dx, 2.3, z + dz), metal, Enum.Material.Metal)
		end
	end
	solid(desk, "Assento", Vector3.new(2.5, 0.3, 2.1), Vector3.new(x, 2.5, z + 3.3), seat, Enum.Material.SmoothPlastic)
	solid(desk, "Encosto", Vector3.new(2.5, 2, 0.25), Vector3.new(x, 3.5, z + 4.25), seat, Enum.Material.SmoothPlastic)
	detail(desk, "BordaEncosto", Vector3.new(2.36, 0.13, 0.05), Vector3.new(x, 4.29, z + 4.38), metal)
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
	taskPoint(exclusives, "Cesto_Cesta", Vector3.new(4, 3, 4), Vector3.new(20, 2.5, 36), rgb(230, 130, 60), "Cesta", smooth)
	taskPoint(exclusives, "Placar_TrocarPlacar", Vector3.new(9, 5, 1), Vector3.new(16, 4.5, 10), rgb(30, 36, 50), "TrocarPlacar", smooth)
	taskPoint(exclusives, "Bebedouro_TrocarSuco", Vector3.new(3, 4, 2), Vector3.new(-14, 3, -6), rgb(90, 170, 220), "TrocarSuco", smooth)
	taskPoint(exclusives, "Lanches_RoubarMerenda", Vector3.new(6, 3, 3), Vector3.new(-48, 2.5, 34), rgb(120, 120, 130), "RoubarMerenda", Enum.Material.Metal)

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

-- ---------------------------------------------------------------------------
-- Colégio (protótipo em fases): uma escola só; cada aula é uma fase em uma sala diferente.
-- Fase 1 Sala de aula (NO), 2 Ginásio (SO), 3 Laboratório de Química (NE), 4 Refeitório (SE).
-- Ocupa x -60..60 (mais a diretoria até x 84) e z -48..48.
-- ---------------------------------------------------------------------------
local function sign(parent, text, position, size, face, color, textColor)
	local board = solid(parent, "Placa_" .. text, size, position, color or rgb(36, 58, 92), Enum.Material.SmoothPlastic)
	board.CanCollide = false
	local surface = Instance.new("SurfaceGui")
	surface.Face = face
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = textColor or rgb(255, 244, 200)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.Parent = surface
	return board
end

local function stagePoint(parent, name, size, position, color, taskName, stageNumber, material)
	local point = taskPoint(parent, name, size, position, color, taskName, material)
	point:SetAttribute("Fase", stageNumber)
	return point
end

local function hideSpot(part, text)
	part:SetAttribute("Esconderijo", true)
	part:SetAttribute("EsconderijoTexto", text)
	return part
end

local function chalkboard(parent, name, center, width, text, face)
	local group = folder(parent, "Model", name)
	solid(group, "Moldura", Vector3.new(width + 1, 8, 0.5), center, rgb(132, 83, 48), Enum.Material.Wood)
	local lousa = solid(group, "Lousa", Vector3.new(width, 7, 0.2), center + Vector3.new(0, 0, face), rgb(38, 95, 78), Enum.Material.SmoothPlastic)
	local surface = Instance.new("SurfaceGui")
	surface.Face = if face > 0 then Enum.NormalId.Back else Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.Parent = lousa
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = rgb(245, 245, 238)
	label.Font = Enum.Font.Cartoon
	label.TextScaled = true
	label.Text = text
	label.Parent = surface
	return group, lousa
end

function MapFactory.buildColegio()
	local model = Instance.new("Model")
	model.Name = "Colegio"
	local floors = folder(model, "Model", "Pisos")
	local walls = folder(model, "Model", "Paredes")
	local exclusives = folder(model, "Folder", "PontosExclusivos")
	local decor = folder(model, "Model", "Decoracao")
	local smooth = Enum.Material.SmoothPlastic
	local paint = rgb(250, 232, 190)
	local paintSide = rgb(238, 214, 168)

	-- Pisos
	solid(floors, "PisoSala", Vector3.new(60, 1, 40), Vector3.new(-30, 0.5, -28), rgb(218, 185, 130), Enum.Material.WoodPlanks)
	solid(floors, "PisoLab", Vector3.new(60, 1, 40), Vector3.new(30, 0.5, -28), rgb(160, 190, 202), smooth)
	solid(floors, "PisoGinasio", Vector3.new(60, 1, 40), Vector3.new(-30, 0.5, 28), rgb(214, 150, 84), Enum.Material.WoodPlanks)
	solid(floors, "PisoRefeitorio", Vector3.new(60, 1, 40), Vector3.new(30, 0.5, 28), rgb(240, 214, 160), smooth)
	solid(floors, "PisoCorredor", Vector3.new(120, 1, 16), Vector3.new(0, 0.5, 0), rgb(222, 222, 214), smooth)
	solid(model, "PisoDiretoria", Vector3.new(24, 1, 24), Vector3.new(72, 0.5, 0), rgb(160, 108, 122), Enum.Material.Fabric)
	-- Faixa colorida no corredor e linhas da quadra
	solid(floors, "FaixaCorredor", Vector3.new(120, 0.1, 2), Vector3.new(0, 1.05, 0), rgb(92, 153, 178), smooth).CanCollide = false
	local lineColor = rgb(250, 250, 245)
	local court = marker(model, "LimiteQuadra", Vector3.new(-30, 7, 28))
	court.Size = Vector3.new(50, 12, 28)
	court.CanTouch = false
	for _, spec in {
		{ Vector3.new(50, 0.1, 0.6), Vector3.new(-30, 1.05, 14) }, { Vector3.new(50, 0.1, 0.6), Vector3.new(-30, 1.05, 42) },
		{ Vector3.new(0.6, 0.1, 28), Vector3.new(-55, 1.05, 28) }, { Vector3.new(0.6, 0.1, 28), Vector3.new(-5, 1.05, 28) },
		{ Vector3.new(0.6, 0.1, 28), Vector3.new(-30, 1.05, 28) },
	} do
		solid(floors, "LinhaQuadra", spec[1], spec[2], lineColor, smooth).CanCollide = false
	end
	local circle = solid(floors, "CirculoCentral", Vector3.new(0.1, 10, 10), Vector3.new(-30, 1.05, 28), rgb(240, 120, 70), smooth)
	circle.Shape = Enum.PartType.Cylinder
	circle.Orientation = Vector3.new(0, 0, 90)
	circle.CanCollide = false
	circle.Transparency = 0.5

	-- Paredes
	wallWithGaps(walls, "ExtNorte", -60, -48, 60, -48, nil, paint)
	wallWithGaps(walls, "ExtSul", -60, 48, 60, 48, nil, paint)
	wallWithGaps(walls, "ExtOeste", -60, -48, -60, 48, nil, paintSide)
	wallWithGaps(walls, "ExtLeste", 60, -48, 60, 48, { { -4, 4 } }, paintSide)
	wallWithGaps(walls, "CorredorNorte", -60, -8, 60, -8, { { -34, -26 }, { 26, 34 } }, paint)
	wallWithGaps(walls, "CorredorSul", -60, 8, 60, 8, { { -36, -24 }, { 24, 36 } }, paint)
	wallWithGaps(walls, "DivisoriaNorte", 0, -48, 0, -8, nil, paintSide)
	wallWithGaps(walls, "DivisoriaSul", 0, 8, 0, 48, nil, paintSide)
	wallWithGaps(walls, "DiretoriaNorte", 60, -12, 84, -12, nil, paint)
	wallWithGaps(walls, "DiretoriaSul", 60, 12, 84, 12, nil, paint)
	wallWithGaps(walls, "DiretoriaLeste", 84, -12, 84, 12, nil, paintSide)

	-- Placas nas portas (lado do corredor)
	sign(decor, "SALA DE AULA", Vector3.new(-30, 12.6, -7.4), Vector3.new(14, 2.4, 0.3), Enum.NormalId.Back, rgb(54, 110, 160))
	sign(decor, "LABORATÓRIO", Vector3.new(30, 12.6, -7.4), Vector3.new(14, 2.4, 0.3), Enum.NormalId.Back, rgb(60, 150, 110))
	sign(decor, "GINÁSIO", Vector3.new(-30, 12.6, 7.4), Vector3.new(14, 2.4, 0.3), Enum.NormalId.Front, rgb(220, 120, 50))
	sign(decor, "REFEITÓRIO", Vector3.new(30, 12.6, 7.4), Vector3.new(14, 2.4, 0.3), Enum.NormalId.Front, rgb(190, 70, 70))
	sign(decor, "DIRETORIA", Vector3.new(59.4, 12.4, 0), Vector3.new(12, 2.4, 0.3), Enum.NormalId.Front, rgb(110, 50, 70)).Orientation = Vector3.new(0, 90, 0)

	local fixtures = folder(model, "Model", "SinalizacaoELuzes")
	local function visualPart(name, size, position, color, material)
		return detail(fixtures, name, size, position, color, material)
	end
	for _, room in {
		{ "Sala", -30, -1, 8, rgb(64, 133, 177), rgb(255, 220, 162) },
		{ "Ginasio", -30, 1, 12, rgb(220, 129, 58), rgb(255, 230, 182) },
		{ "Laboratorio", 30, -1, 8, rgb(68, 157, 120), rgb(189, 232, 228) },
		{ "Refeitorio", 30, 1, 12, rgb(191, 99, 79), rgb(255, 213, 164) },
	} do
		local name, x, side, width, color, lightColor = table.unpack(room)
		local doorZ = 8 * side
		if name == "Sala" then
			entranceDoor(model, x, doorZ, width, side)
		else
			for jamb = -1, 1, 2 do
				visualPart(`Batente{name}{jamb}`, Vector3.new(0.22, 10.2, 1.18), Vector3.new(x + jamb * (width / 2 + 0.12), 6.1, doorZ), color, smooth)
			end
			visualPart(`Travessa{name}`, Vector3.new(width + 0.46, 0.38, 1.2), Vector3.new(x, 11.25, doorZ), color, smooth)
		end
		visualPart(`Soleira{name}`, Vector3.new(width, 0.08, 2), Vector3.new(x, 1.055, doorZ), color, smooth)
		for fixture = -1, 1, 2 do
			local position = Vector3.new(x + 12 * fixture, 13.9, 27 * side)
			visualPart(`Viga{name}{fixture}`, Vector3.new(0.55, 0.65, 39), Vector3.new(position.X, 14.35, 28 * side), rgb(93, 103, 98), smooth)
			visualPart(`Carcaca{name}{fixture}`, Vector3.new(10, 0.35, 1.6), position, rgb(50, 62, 63), Enum.Material.Metal)
			local diffuser = visualPart(`Luz{name}{fixture}`, Vector3.new(9.4, 0.18, 1.1), position - Vector3.new(0, 0.24, 0), lightColor, Enum.Material.Neon)
			local light = Instance.new("SurfaceLight")
			light.Face = Enum.NormalId.Bottom
			light.Angle = 115
			light.Range = 20
			light.Brightness = 0.65
			light.Color = lightColor
			light.Parent = diffuser
		end
	end

	-- ===== Fase 1: Sala de aula (x -60..0, z -48..-8) =====
	local salaBoard = chalkboard(model, "Quadro", Vector3.new(-30, 9, -47.2), 19, "Hoje: PROVA SURPRESA!", 0.32)
	salaBoard:SetAttribute("Fase", 1)
	local teacherDesk = folder(model, "Model", "MesaDoProfessor")
	teacherDesk:SetAttribute("Fase", 1)
	solid(teacherDesk, "Tampo", Vector3.new(8, 0.5, 3.5), Vector3.new(-8, 4, -43), rgb(146, 92, 56), Enum.Material.Wood)
	for _, x in { -11.3, -4.7 } do
		for _, z in { -44.3, -41.7 } do
			solid(teacherDesk, "Pe", Vector3.new(0.4, 3, 0.4), Vector3.new(x, 2.5, z), rgb(104, 68, 49), smooth)
		end
	end
	solid(teacherDesk, "Livro", Vector3.new(2, 0.2, 1.3), Vector3.new(-9, 4.36, -43), rgb(195, 73, 65), smooth)
	local desks = folder(model, "Folder", "Carteiras")
	desks:SetAttribute("Fase", 1)
	local deskIndex = 0
	for _, z in { -32, -23, -14 } do
		for _, x in { -52, -42, -18, -8 } do
			deskIndex += 1
			MapFactory.desk(desks, `Carteira_{deskIndex}`, x, z)
		end
	end
	for _, z in { -36, -22, -10 } do
		classroomWindow(decor, -59.35, z, 1, "JanelaSala")
	end
	detail(decor, "Tapete", Vector3.new(15, 0.06, 4.8), Vector3.new(-30, 1.04, -40), rgb(55, 117, 122), Enum.Material.Fabric)
	detail(decor, "CentroTapete", Vector3.new(14.5, 0.05, 4.3), Vector3.new(-30, 1.056, -40), rgb(78, 147, 146), Enum.Material.Fabric)
	solid(decor, "Armario", Vector3.new(5, 7, 2), Vector3.new(-57, 4.5, -44), rgb(103, 161, 155), Enum.Material.Wood)
	classroomCabinet(decor, -57, -44, 5, 7)
	solid(decor, "Lixeira", Vector3.new(2, 2.4, 2), Vector3.new(-2.5, 2.2, -12), rgb(87, 126, 135), Enum.Material.Metal)
	detail(decor, "PainelParedeSala", Vector3.new(0.13, 3.2, 38), Vector3.new(-59.42, 2.65, -28), rgb(154, 192, 177))
	for _, x in { -46, -14 } do
		detail(decor, "PainelParedeSala", Vector3.new(26, 3.2, 0.13), Vector3.new(x, 2.65, -47.42), rgb(154, 192, 177))
	end

	-- ===== Fase 2: Ginásio (x -60..0, z 8..48) =====
	local _, gymBoard = chalkboard(model, "Prancheta", Vector3.new(-30, 9, 47.1), 16, "ESTRATÉGIA: 4-4-2", -0.32)
	gymBoard.Color = rgb(250, 250, 245)
	gymBoard.Parent:SetAttribute("Fase", 2)
	for _, child in gymBoard.Parent:GetChildren() do
		if child.Name == "Moldura" then
			child.Color = rgb(60, 70, 90)
		end
	end
	local gymLabel = gymBoard:FindFirstChildOfClass("SurfaceGui")
	if gymLabel then
		gymLabel:FindFirstChildOfClass("TextLabel").TextColor3 = rgb(40, 60, 100)
	end
	local gymProps = folder(model, "Model", "Quadra")
	gymProps:SetAttribute("Fase", 2)
	for _, x in { -57, -3 } do
		solid(gymProps, "PosteCesta", Vector3.new(1, 12, 1), Vector3.new(x, 7, 28), rgb(190, 190, 195), Enum.Material.Metal)
		local dir = if x < -30 then 1 else -1
		solid(gymProps, "Tabela", Vector3.new(0.4, 5, 7), Vector3.new(x + dir, 12, 28), rgb(245, 245, 245), smooth)
		local ring = solid(gymProps, "Aro", Vector3.new(0.3, 3, 3), Vector3.new(x + dir * 2.5, 10.5, 28), rgb(240, 100, 40), smooth)
		ring.Shape = Enum.PartType.Cylinder
		ring.Orientation = Vector3.new(0, 0, 90)
		ring.CanCollide = false
	end
	hideSpot(solid(gymProps, "Colchonetes", Vector3.new(8, 3, 4), Vector3.new(-52, 2.5, 12), rgb(70, 130, 200), smooth), "Esconder-se atrás dos colchonetes")
	hideSpot(solid(gymProps, "Arquibancada", Vector3.new(3, 7, 16), Vector3.new(-4, 4.5, 38), rgb(180, 140, 90), Enum.Material.Wood), "Esconder-se atrás da arquibancada")
	solid(gymProps, "DegrauArquibancada", Vector3.new(3, 3.5, 16), Vector3.new(-7, 2.75, 38), rgb(200, 160, 105), Enum.Material.Wood)
	local ball = stagePoint(exclusives, "Bola_ChutarBola", Vector3.new(4, 4, 4), Vector3.new(-30, 3, 28), rgb(224, 120, 40), "ChutarBola", 2, smooth)
	ball.Shape = Enum.PartType.Ball
	stagePoint(exclusives, "Cesto_Cesta", Vector3.new(5, 3, 4), Vector3.new(-52, 2.5, 28), rgb(230, 130, 60), "Cesta", 2, smooth)
	local score = stagePoint(exclusives, "Placar_TrocarPlacar", Vector3.new(9, 5, 1), Vector3.new(-12, 4.5, 10), rgb(30, 36, 50), "TrocarPlacar", 2, smooth)
	local scoreGui = Instance.new("SurfaceGui")
	scoreGui.Face = Enum.NormalId.Back
	scoreGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	scoreGui.PixelsPerStud = 40
	scoreGui.Parent = score
	local scoreText = Instance.new("TextLabel")
	scoreText.Size = UDim2.fromScale(1, 1)
	scoreText.BackgroundTransparency = 1
	scoreText.TextColor3 = rgb(255, 80, 70)
	scoreText.Font = Enum.Font.Arcade
	scoreText.TextScaled = true
	scoreText.Text = "CASA 0 x 0 VISITANTE"
	scoreText.Parent = scoreGui

	-- ===== Fase 3: Laboratório de Química (x 0..60, z -48..-8) =====
	local labBoard = chalkboard(model, "QuadroLab", Vector3.new(30, 9, -47.2), 19, "H2O + NaCl = ???", 0.32)
	labBoard:SetAttribute("Fase", 3)
	local labProps = folder(model, "Model", "Bancadas")
	labProps:SetAttribute("Fase", 3)
	for _, x in { 14, 46 } do
		solid(labProps, "TampoBancada", Vector3.new(12, 0.5, 4), Vector3.new(x, 4.25, -30), rgb(40, 50, 60), smooth)
		solid(labProps, "CorpoBancada", Vector3.new(11, 3, 3.4), Vector3.new(x, 2.5, -30), rgb(210, 220, 225), smooth)
	end
	local misturar = stagePoint(exclusives, "Bancada_Misturar", Vector3.new(6, 3.4, 3.4), Vector3.new(14, 2.7, -30), rgb(110, 190, 120), "Misturar", 3, smooth)
	misturar.Material = Enum.Material.Neon
	misturar.Transparency = 0.15
	stagePoint(exclusives, "Bancada_Microscopio", Vector3.new(6, 3.4, 3.4), Vector3.new(46, 2.7, -30), rgb(150, 130, 210), "Microscopio", 3, smooth)
	stagePoint(exclusives, "Bancada_Explodir", Vector3.new(7, 3.4, 3.4), Vector3.new(30, 2.7, -18), rgb(235, 100, 80), "Explodir", 3, smooth)
	for index, x in { 11, 14, 17, 43, 46, 49 } do
		local flask = solid(labProps, "Frasco", Vector3.new(1.2, 1.8, 1.2), Vector3.new(x, 5.4, -30 - (index % 2)), Color3.fromHSV(index / 7, 0.6, 1), Enum.Material.Neon)
		flask.Shape = Enum.PartType.Cylinder
		flask.Orientation = Vector3.new(0, 0, 90)
		flask.CanCollide = false
	end
	for _, spec in { { 3, -22 }, { 57, -22 } } do
		hideSpot(solid(labProps, "ArmarioReagentes", Vector3.new(2, 9, 10), Vector3.new(spec[1], 5.5, spec[2]), rgb(90, 140, 160), smooth), "Esconder-se atrás do armário")
	end
	local tank = solid(labProps, "TanqueBorbulhante", Vector3.new(4, 7, 4), Vector3.new(56, 4.5, -40), rgb(120, 255, 180), Enum.Material.Glass)
	tank.Shape = Enum.PartType.Cylinder
	tank.Orientation = Vector3.new(0, 0, 90)
	tank.Size = Vector3.new(7, 4, 4)
	tank.Transparency = 0.45
	local tankLight = Instance.new("PointLight")
	tankLight.Color = rgb(120, 255, 180)
	tankLight.Range = 14
	tankLight.Parent = tank
	sign(decor, "TABELA PERIÓDICA", Vector3.new(59.3, 9, -26), Vector3.new(0.3, 5, 14), Enum.NormalId.Left, rgb(240, 240, 235), rgb(60, 60, 90))

	-- ===== Fase 4: Refeitório (x 0..60, z 8..48) =====
	local _, menu = chalkboard(model, "Cardapio", Vector3.new(59.1, 9, 28), 16, "CARDÁPIO: SOPA DO DIA", -0.32)
	menu.Parent:SetAttribute("Fase", 4)
	for _, child in menu.Parent:GetChildren() do
		if child:IsA("BasePart") then
			child.Orientation = Vector3.new(0, 90, 0)
		end
	end
	local menuGui = menu:FindFirstChildOfClass("SurfaceGui")
	if menuGui then
		menuGui.Face = Enum.NormalId.Front
	end
	menu.Position = Vector3.new(59.1 - 0.32, 9, 28)
	local tables = folder(model, "Model", "MesasRefeitorio")
	tables:SetAttribute("Fase", 4)
	for _, x in { 12, 44 } do
		for _, z in { 18, 28, 38 } do
			solid(tables, "TampoMesa", Vector3.new(12, 0.4, 3.5), Vector3.new(x, 3.7, z), rgb(176, 120, 76), Enum.Material.Wood)
			solid(tables, "BaseMesa", Vector3.new(11, 2.6, 0.6), Vector3.new(x, 2.3, z), rgb(150, 96, 60), Enum.Material.Wood)
			for _, dz in { -2.6, 2.6 } do
				solid(tables, "Banco", Vector3.new(11, 0.4, 1.4), Vector3.new(x, 2.4, z + dz), rgb(205, 80, 70), smooth)
			end
		end
	end
	stagePoint(exclusives, "Balcao_RoubarMerenda", Vector3.new(16, 4, 3), Vector3.new(24, 3, 45.5), rgb(120, 120, 130), "RoubarMerenda", 4, smooth)
	stagePoint(exclusives, "Mesa_GuerraDeComida", Vector3.new(8, 3, 3), Vector3.new(30, 2.5, 36), rgb(230, 150, 70), "GuerraDeComida", 4, smooth)
	stagePoint(exclusives, "Bebedouro_TrocarSuco", Vector3.new(3, 4, 5), Vector3.new(55, 3, 14), rgb(90, 170, 220), "TrocarSuco", 4, smooth)
	for _, x in { 20, 40 } do
		local pillar = solid(tables, "Pilar", Vector3.new(13, 3, 3), Vector3.new(x, 7.5, 24), rgb(235, 220, 190), smooth)
		pillar.Shape = Enum.PartType.Cylinder
		pillar.Orientation = Vector3.new(0, 0, 90)
		hideSpot(pillar, "Esconder-se atrás do pilar")
		for _, band in { 2.5, 12 } do
			local ring = solid(tables, "FaixaPilar", Vector3.new(1, 3.4, 3.4), Vector3.new(x, band, 24), rgb(210, 90, 110), smooth)
			ring.Shape = Enum.PartType.Cylinder
			ring.Orientation = Vector3.new(0, 0, 90)
			ring.CanCollide = false
		end
	end
	solid(decor, "Fruteira", Vector3.new(4, 0.4, 4), Vector3.new(36, 4, 45.5), rgb(210, 160, 60), Enum.Material.Wood)

	-- ===== Corredor, armários e Diretoria =====
	local lockers = folder(model, "Model", "Armarios")
	local northDoors = { { -34, -26 }, { 26, 34 } }
	local southDoors = { { -36, -24 }, { 24, 36 } }
	local function blocked(x, gaps)
		for _, gap in gaps do
			if x + 3.5 > gap[1] and x - 3.5 < gap[2] then
				return true
			end
		end
		return false
	end
	for locker = 1, 9 do
		local x = -56 + (locker - 1) * 14
		local color = rgb(80 + (locker % 3) * 30, 120, 150)
		if not blocked(x, northDoors) then
			solid(lockers, `ArmarioN_{locker}`, Vector3.new(5, 7, 1.5), Vector3.new(x, 4.5, -6.9), color, Enum.Material.Metal)
		end
		if not blocked(x, southDoors) then
			solid(lockers, `ArmarioS_{locker}`, Vector3.new(5, 7, 1.5), Vector3.new(x, 4.5, 6.9), color, Enum.Material.Metal)
		end
	end
	solid(model, "MesaDiretor", Vector3.new(10, 0.5, 4), Vector3.new(76, 4, -8), rgb(100, 70, 50), Enum.Material.Wood)
	solid(model, "SofaDiretoria", Vector3.new(3, 2, 10), Vector3.new(82, 2, 4), rgb(150, 60, 60), Enum.Material.Fabric)

	-- ===== Pontos de partida por fase, entrada e castigo =====
	local spawnSets = {
		[1] = { Professor = { -30, -39 }, Alunos = { { -47, -27 }, { -13, -27 }, { -30, -30 }, { -30, -20 }, { -47, -18 }, { -13, -18 } } },
		[2] = { Professor = { -30, 39 }, Alunos = { { -48, 16 }, { -12, 16 }, { -48, 38 }, { -12, 30 }, { -22, 16 }, { -38, 38 } } },
		[3] = { Professor = { 30, -39 }, Alunos = { { 14, -40 }, { 46, -40 }, { 10, -18 }, { 50, -18 }, { 22, -14 }, { 38, -14 } } },
		[4] = { Professor = { 54, 28 }, Alunos = { { 26, 22 }, { 34, 22 }, { 26, 31 }, { 34, 31 }, { 30, 18 }, { 30, 42 } } },
	}
	for stageNumber, set in spawnSets do
		local spawns = folder(model, "Folder", if stageNumber == 1 then "Spawns" else `Spawns{stageNumber}`)
		marker(spawns, "Professor", Vector3.new(set.Professor[1], 4, set.Professor[2]))
		for number, position in set.Alunos do
			marker(spawns, `Aluno{number}`, Vector3.new(position[1], 4, position[2]))
		end
	end
	marker(model, "Entrada", Vector3.new(-30, 4, 0))
	marker(model, "EntradaSala", Vector3.new(-30, 4, -12))
	marker(model, "Diretoria", Vector3.new(74, 4, 0))

	local patrol = folder(model, "Folder", "Patrulha")
	for stageNumber, points in {
		[1] = { { -30, -28 }, { -47, -18 }, { -13, -28 }, { -30, -14 } },
		[2] = { { -30, 20 }, { -30, 38 }, { -48, 28 }, { -12, 28 } },
		[3] = { { 30, -36 }, { 14, -18 }, { 46, -18 }, { 30, -12 } },
		[4] = { { 24, 28 }, { 55, 38 }, { 55, 18 }, { 30, 28 } },
	} do
		for number, position in points do
			local point = marker(patrol, `Fase{stageNumber}_{number}`, Vector3.new(position[1], 3, position[2]))
			point:SetAttribute("Fase", stageNumber)
		end
	end


	-- ===== Acabamento visual por sala (rodapé colorido, relógio, cartazes, plantas, comida, frascos) =====
	local function trim(x1, z1, x2, z2, color, doorWidth)
		local halfX, halfZ = (x2 - x1) / 2, (z2 - z1) / 2
		local cx, cz = (x1 + x2) / 2, (z1 + z2) / 2
		for side = -1, 1, 2 do
			local z = cz + side * (halfZ - 0.62)
			if doorWidth and math.abs(z) < 10 then
				local span = halfX - doorWidth / 2 - 0.5
				for half = -1, 1, 2 do
					detail(decor, "Rodape", Vector3.new(span, 1.4, 0.25), Vector3.new(cx + half * (doorWidth / 2 + span / 2), 2, z), color)
				end
			else
				detail(decor, "Rodape", Vector3.new(halfX * 2 - 1, 1.4, 0.25), Vector3.new(cx, 2, z), color)
			end
			detail(decor, "Rodape", Vector3.new(0.25, 1.4, halfZ * 2 - 1), Vector3.new(cx + side * (halfX - 0.62), 2, cz), color)
		end
	end
	trim(-60, -48, 0, -8, rgb(86, 137, 130), 8)
	trim(-60, 8, 0, 48, rgb(230, 110, 50), 12)
	trim(0, -48, 60, -8, rgb(60, 170, 130), 8)
	trim(0, 8, 60, 48, rgb(210, 90, 110), 12)
	local function clock(x, y, z, face)
		local dial = solid(decor, "Relogio", Vector3.new(0.3, 3.4, 3.4), Vector3.new(x, y, z), rgb(250, 250, 245), smooth)
		dial.Shape = Enum.PartType.Cylinder
		dial.Orientation = Vector3.new(0, 90, 0)
		dial.CanCollide = false
		local depth = if face == 0 then 0.25 else -0.25 -- face 0: parede norte (relógio olha para +Z)
		solid(decor, "PonteiroHora", Vector3.new(0.15, 1, 0.1), Vector3.new(x, y + 0.5, z + depth), rgb(30, 30, 40), smooth).CanCollide = false
		solid(decor, "PonteiroMinuto", Vector3.new(1.3, 0.15, 0.1), Vector3.new(x + 0.6, y, z + depth), rgb(30, 30, 40), smooth).CanCollide = false
	end
	local function poster(x, y, z, width, height, text, color, face)
		local board = solid(decor, "Cartaz", Vector3.new(width, height, 0.2), Vector3.new(x, y, z), color, smooth)
		board.CanCollide = false
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = rgb(40, 40, 60)
		label.Font = Enum.Font.Cartoon
		label.TextScaled = true
		label.Text = text
		label.Parent = gui
		return board
	end
	local function plant(x, z)
		local pot = solid(decor, "Vaso", Vector3.new(2.4, 2.4, 2.4), Vector3.new(x, 2.2, z), rgb(190, 100, 70), Enum.Material.Concrete)
		local leaves = solid(decor, "Planta", Vector3.new(4, 4, 4), Vector3.new(x, 5, z), rgb(70, 150, 80), Enum.Material.Grass)
		leaves.Shape = Enum.PartType.Ball
		pot.CanCollide = true
	end
	-- Sala de aula
	clock(-30, 14.2, -47.2, 0)
	poster(-59.3, 9, -20, 6, 5, "MAPA", rgb(235, 220, 160), Enum.NormalId.Right)
	poster(-52, 9, -47.2, 5, 6, "REGRAS: SILÊNCIO!", rgb(250, 240, 200), Enum.NormalId.Back)
	plant(-57, -10)
	plant(-3, -46)
	for index, color in { rgb(200, 70, 70), rgb(70, 130, 200), rgb(90, 180, 90) } do
		solid(decor, "LivroEstante", Vector3.new(1, 1.6, 0.6), Vector3.new(-57 + index * 1.1, 8.2, -44), color, smooth)
	end
	-- Ginásio
	for index, x in { -52, -40, -20, -8 } do
		local banner = solid(decor, "Faixa", Vector3.new(4, 7, 0.2), Vector3.new(x, 10, 47.2), Color3.fromHSV(index / 5, 0.6, 0.95), Enum.Material.Fabric)
		banner.CanCollide = false
	end
	solid(decor, "BancoReserva", Vector3.new(10, 1, 2.4), Vector3.new(-30, 2, 44), rgb(180, 130, 80), Enum.Material.Wood)
	for index = 1, 3 do
		local extra = solid(decor, "BolaReserva", Vector3.new(2, 2, 2), Vector3.new(-33 + index * 3, 3.5, 44), rgb(220, 110, 40), smooth)
		extra.Shape = Enum.PartType.Ball
		extra.CanCollide = false
	end
	clock(-30, 14.2, 47.2, 180)
	plant(-57, 45)
	-- Laboratório
	clock(55, 12.5, -47.2, 0)
	poster(14, 8, -8.6, 8, 4, "CUIDADO: PRODUTOS QUÍMICOS", rgb(250, 220, 60), Enum.NormalId.Front)
	for _, spec in { { 3, -22 }, { 57, -22 } } do
		for level = 1, 3 do
			for bottle = 1, 4 do
				local flask = solid(decor, "Garrafa", Vector3.new(1, 1.8, 1), Vector3.new(spec[1] + (if spec[1] < 30 then 1.4 else -1.4), 2.4 + level * 2.2, spec[2] - 5 + bottle * 2.2), Color3.fromHSV((level * 4 + bottle) / 14, 0.65, 1), Enum.Material.Neon)
				flask.Shape = Enum.PartType.Cylinder
				flask.Orientation = Vector3.new(0, 0, 90)
				flask.CanCollide = false
			end
		end
	end
	for index = 0, 5 do
		solid(decor, "FaixaPerigo", Vector3.new(1.6, 0.08, 6), Vector3.new(21 + index * 3.6, 1.06, -18), if index % 2 == 0 then rgb(250, 210, 40) else rgb(30, 30, 30), smooth).CanCollide = false
	end
	-- Detalhes das estações de tarefa
	for index, color in { rgb(120, 255, 160), rgb(255, 90, 90), rgb(120, 190, 255) } do
		local flask = solid(decor, "FrascoGrande", Vector3.new(2.6, 1.6, 1.6), Vector3.new(27 + index * 3, 5.4, -18), color, Enum.Material.Neon)
		flask.Shape = Enum.PartType.Cylinder
		flask.Orientation = Vector3.new(0, 0, 90)
		flask.CanCollide = false
	end
	for index, color in { rgb(230, 70, 60), rgb(250, 200, 60), rgb(110, 190, 90), rgb(250, 160, 80) } do
		local food = solid(decor, "ComidaGuerra", Vector3.new(1.6, 1.6, 1.6), Vector3.new(26.8 + index * 1.7, 4.8, 36), color, smooth)
		food.Shape = Enum.PartType.Ball
		food.CanCollide = false
	end
	solid(decor, "TampoBalcao", Vector3.new(17, 0.5, 4), Vector3.new(24, 5.2, 45.5), rgb(200, 200, 210), smooth).CanCollide = false
	local glassGuard = solid(decor, "VidroBalcao", Vector3.new(17, 2, 0.2), Vector3.new(24, 6.5, 44), rgb(180, 220, 240), Enum.Material.Glass)
	glassGuard.Transparency = 0.5
	glassGuard.CanCollide = false
	-- Refeitório
	clock(30, 12.5, 8.7, 0)
	for _, x in { 12, 44 } do
		for _, z in { 18, 28, 38 } do
			solid(decor, "Bandeja", Vector3.new(2.4, 0.15, 1.6), Vector3.new(x - 2, 4, z), rgb(90, 100, 120), smooth).CanCollide = false
			local food = solid(decor, "Comida", Vector3.new(1, 1, 1), Vector3.new(x - 2, 4.5, z), Color3.fromHSV(((x + z) % 7) / 7, 0.7, 0.95), smooth)
			food.Shape = Enum.PartType.Ball
			food.CanCollide = false
			solid(decor, "Copo", Vector3.new(0.7, 1.1, 0.7), Vector3.new(x + 2, 4.3, z), rgb(120, 190, 240), Enum.Material.Glass).CanCollide = false
		end
	end
	plant(57, 45)
	plant(3, 45)
	poster(10, 8, 8.6, 8, 4, "HOJE: SOPA DO DIA", rgb(255, 230, 190), Enum.NormalId.Back)
	-- Corredor
	for _, x in { -48, -16, 16, 48 } do
		poster(x, 9, -7.35, 6, 4, "AVISOS", rgb(245, 240, 210), Enum.NormalId.Back)
		local lamp = solid(decor, "Lampada", Vector3.new(6, 0.4, 1.2), Vector3.new(x, 15.2, 0), rgb(255, 250, 225), Enum.Material.Neon)
		lamp.CanCollide = false
	end
	clock(0, 11.5, -7.35, 0)
	plant(-57, 4)
	plant(57, -6.5)
	solid(decor, "VitrineTrofeus", Vector3.new(6, 6, 1.4), Vector3.new(6, 4.5, 6.9), rgb(120, 170, 200), Enum.Material.Glass).Transparency = 0.35
	-- Diretoria: castigo, diploma e mesa do diretor
	trim(60, -12, 84, 12, rgb(110, 50, 70))
	for index = 1, 4 do
		solid(decor, "CadeiraCastigo", Vector3.new(2, 0.4, 2), Vector3.new(66 + index * 3.6, 2.6, 10), rgb(160, 60, 60), smooth)
		solid(decor, "EncostoCastigo", Vector3.new(2, 2.4, 0.3), Vector3.new(66 + index * 3.6, 3.8, 10.9), rgb(160, 60, 60), smooth)
		solid(decor, "PeCastigo", Vector3.new(0.4, 1.4, 0.4), Vector3.new(66 + index * 3.6, 1.7, 10), rgb(70, 40, 40), smooth)
	end
	poster(72, 9, -11.4, 9, 4, "FICA DE CASTIGO!", rgb(250, 235, 200), Enum.NormalId.Back)
	poster(83.4, 8, 0, 6, 4.5, "DIPLOMA DO DIRETOR", rgb(245, 225, 160), Enum.NormalId.Left)
	solid(decor, "BandeiraMastro", Vector3.new(0.3, 8, 0.3), Vector3.new(82, 5, -9), rgb(190, 190, 195), Enum.Material.Metal)
	solid(decor, "Bandeira", Vector3.new(3, 2, 0.1), Vector3.new(80.4, 8.2, -9), rgb(60, 130, 200), Enum.Material.Fabric).CanCollide = false
	local trophy = solid(decor, "Trofeu", Vector3.new(1.2, 2, 1.2), Vector3.new(6, 4.2, 6.9), rgb(255, 205, 60), Enum.Material.Metal)
	trophy.CanCollide = false

	-- Fases: nome, meta de pontos e dica mostrada na tela.
	local stages = folder(model, "Folder", "Fases")
	for number, info in {
		{ "Sala de aula", 12, "Prova surpresa! Faça bagunça quando o professor virar para a lousa." },
		{ "Ginásio", 12, "Dentro das linhas, o professor flagra por contato. Fuja, esconda-se e faça as tarefas." },
		{ "Laboratório de Química", 14, "Laboratório: Explodir e Misturar soltam fumaça que esconde você do professor." },
		{ "Refeitório", 16, "Refeitório: suco e comida deixam poças que atrasam o professor." },
	} do
		local entry = folder(stages, "Folder", `Fase{number}`)
		entry:SetAttribute("Ordem", number)
		entry:SetAttribute("Nome", info[1])
		entry:SetAttribute("Meta", info[2])
		entry:SetAttribute("Dica", info[3])
		if number == 2 then
			entry:SetAttribute("TipoDeAula", "EducacaoFisica")
		end
	end

	-- Alunos do ambiente (passeiam pelo corredor e pelos pátios)
	model:SetAttribute("AlunosAmbiente", 8)
	local ambient = folder(model, "Folder", "Ambiente")
	for number, position in {
		{ -45, 0 }, { -20, 0 }, { 0, 3 }, { 20, 0 }, { 45, 0 }, { -30, -36 }, { 30, -36 }, { -30, 36 }, { 30, 22 }, { 54, 0 },
	} do
		marker(ambient, `Ponto{number}`, Vector3.new(position[1], 3, position[2]))
	end
	return model
end

-- ---------------------------------------------------------------------------
-- Refeitório (M6.3): salão, cozinha e depósito. Ocupa x -40..40 e z -36..36, com a diretoria ao sul.
-- ---------------------------------------------------------------------------
function MapFactory.buildRefeitorio()
	local model = Instance.new("Model")
	model.Name = "Refeitorio"
	local floors = folder(model, "Model", "Pisos")
	local walls = folder(model, "Model", "Paredes")
	local exclusives = folder(model, "Folder", "PontosExclusivos")
	local decor = folder(model, "Model", "Decoracao")
	local smooth = Enum.Material.SmoothPlastic
	local paint, side = rgb(250, 226, 190), rgb(236, 206, 166)

	solid(floors, "PisoSalao", Vector3.new(58, 1, 72), Vector3.new(-11, 0.5, 0), rgb(226, 196, 150), Enum.Material.WoodPlanks)
	solid(floors, "PisoCozinha", Vector3.new(22, 1, 44), Vector3.new(29, 0.5, -14), rgb(212, 226, 226), smooth)
	solid(floors, "PisoDeposito", Vector3.new(22, 1, 28), Vector3.new(29, 0.5, 22), rgb(150, 140, 128), Enum.Material.Concrete)
	for x = 21, 37, 8 do
		for z = -32, 4, 8 do
			detail(floors, "Ladrilho", Vector3.new(4, 0.06, 4), Vector3.new(x, 1.03, z), rgb(120, 170, 180))
		end
	end

	wallWithGaps(walls, "ExtNorte", -40, -36, 40, -36, nil, paint)
	wallWithGaps(walls, "ExtSul", -40, 36, 40, 36, nil, paint)
	wallWithGaps(walls, "ExtOeste", -40, -36, -40, 36, nil, side)
	wallWithGaps(walls, "ExtLeste", 40, -36, 40, 36, nil, side)
	wallWithGaps(walls, "SalaoCozinha", 18, -36, 18, 8, { { -30, -20 }, { -6, 4 } }, paint)
	wallWithGaps(walls, "SalaoDeposito", 18, 8, 18, 36, { { 16, 26 } }, paint)
	wallWithGaps(walls, "CozinhaDeposito", 18, 8, 40, 8, { { 26, 34 } }, side)

	chalkboard(model, "Cardapio", Vector3.new(-14, 8, -35.2), 20, "CARDÁPIO\nsopa surpresa • suco\npudim", 0.32)
	sign(decor, "COZINHA", Vector3.new(0.3, 2, 8), Vector3.new(17.3, 12, -1), Enum.NormalId.Left)
	sign(decor, "DEPÓSITO", Vector3.new(0.3, 2, 8), Vector3.new(17.3, 12, 21), Enum.NormalId.Left)

	-- Mesa do professor (tarefa da cadeira)
	local teacherDesk = folder(model, "Model", "MesaDoProfessor")
	solid(teacherDesk, "Tampo", Vector3.new(7, 0.5, 3), Vector3.new(4, 4, -30), rgb(146, 92, 56), Enum.Material.Wood)
	for _, x in { 1.2, 6.8 } do
		solid(teacherDesk, "Pe", Vector3.new(0.4, 2.8, 2.4), Vector3.new(x, 2.4, -30), rgb(104, 68, 49), smooth)
	end

	-- Mesas compridas: recebem Bolinha e Cola e servem de esconderijo.
	local desks = folder(model, "Folder", "Carteiras")
	local index = 0
	for _, z in { -16, 0, 16 } do
		for _, x in { -28, -6 } do
			index += 1
			local desk = folder(desks, "Model", `Carteira_{index}`)
			solid(desk, "Tampo", Vector3.new(13, 0.4, 3.6), Vector3.new(x, 3.7, z), rgb(196, 140, 92), Enum.Material.Wood)
			for _, dx in { -5.5, 5.5 } do
				solid(desk, "Pe", Vector3.new(0.5, 2.6, 2.6), Vector3.new(x + dx, 2.3, z), rgb(90, 96, 110), Enum.Material.Metal)
			end
			solid(desk, "Assento", Vector3.new(12, 0.4, 1.4), Vector3.new(x, 2.4, z + 3), rgb(205, 80, 70), smooth)
			for _, dx in { -4, 0, 4 } do
				detail(desk, "Bandeja", Vector3.new(2.2, 0.12, 1.5), Vector3.new(x + dx, 3.96, z - 0.2), rgb(120, 160, 190))
				local apple = detail(desk, "Maca", Vector3.new(0.6, 0.6, 0.6), Vector3.new(x + dx + 0.5, 4.3, z - 0.2), rgb(210, 60, 60))
				apple.Shape = Enum.PartType.Ball
			end
		end
	end
	for _, spot in { { -17, -8 }, { -17, 8 } } do
		hideSpot(solid(model, "Pilar", Vector3.new(3.4, 13, 3.4), Vector3.new(spot[1], 7.5, spot[2]), rgb(230, 170, 90), smooth), "Esconder-se atrás do pilar")
	end

	-- Tarefas exclusivas
	taskPoint(exclusives, "Mesa_GuerraDeComida", Vector3.new(8, 3, 3), Vector3.new(-30, 2.5, 26), rgb(230, 150, 70), "GuerraDeComida", smooth)
	taskPoint(exclusives, "Bebedouro_TrocarSuco", Vector3.new(3, 4.4, 4), Vector3.new(-37.5, 3.2, -26), rgb(90, 170, 220), "TrocarSuco", smooth)
	taskPoint(exclusives, "Balcao_RoubarMerenda", Vector3.new(3, 4, 12), Vector3.new(20.5, 3, -13), rgb(150, 154, 166), "RoubarMerenda", Enum.Material.Metal)
	taskPoint(exclusives, "Panela_Misturar", Vector3.new(4, 3.6, 4), Vector3.new(36, 2.8, -28), rgb(90, 96, 110), "Misturar", Enum.Material.Metal)
	taskPoint(exclusives, "Pia_EntuparPia", Vector3.new(3, 3.4, 9), Vector3.new(37.5, 2.7, -8), rgb(90, 150, 200), "EntuparPia", smooth)
	taskPoint(exclusives, "Sacos_TrocarSal", Vector3.new(5, 3, 3), Vector3.new(36, 2.5, 30), rgb(222, 204, 160), "TrocarSal", Enum.Material.Fabric)
	taskPoint(exclusives, "Pilha_Bandejas", Vector3.new(3, 4, 3), Vector3.new(12, 3, 30), rgb(120, 160, 190), "DerrubarBandejas", smooth)

	-- Cozinha e depósito: móveis e esconderijos.
	local kitchen = folder(model, "Model", "Cozinha")
	hideSpot(solid(kitchen, "Geladeira", Vector3.new(5, 10, 4), Vector3.new(36.5, 6, 3), rgb(232, 236, 240), Enum.Material.Metal), "Esconder-se atrás da geladeira")
	solid(kitchen, "Fogao", Vector3.new(8, 3.4, 4), Vector3.new(27, 2.7, -33), rgb(60, 64, 74), Enum.Material.Metal)
	for _, x in { 25, 29 } do
		local pot = detail(kitchen, "Panela", Vector3.new(1.8, 2.4, 2.4), Vector3.new(x, 5.3, -33), rgb(180, 184, 196), Enum.Material.Metal)
		pot.Shape = Enum.PartType.Cylinder
		pot.Orientation = Vector3.new(0, 0, 90)
	end
	local storage = folder(model, "Model", "Deposito")
	for _, spot in { { 23, 32 }, { 37, 14 } } do
		hideSpot(solid(storage, "Caixas", Vector3.new(4, 6, 4), Vector3.new(spot[1], 4, spot[2]), rgb(176, 130, 80), Enum.Material.WoodPlanks), "Esconder-se atrás das caixas")
	end
	for _, z in { -24, -12, 0, 12, 24 } do
		classroomWindow(decor, -39.3, z, 1, `Janela{z}`)
	end

	-- Partidas, entrada, patrulha e castigo.
	local spawns = folder(model, "Folder", "Spawns")
	marker(spawns, "Professor", Vector3.new(-12, 4, -30))
	for number, position in { { -28, -8 }, { -6, -8 }, { -28, 8 }, { -6, 8 }, { -20, 30 }, { 2, 24 } } do
		marker(spawns, `Aluno{number}`, Vector3.new(position[1], 4, position[2]))
	end
	marker(model, "Entrada", Vector3.new(12, 4, -30))
	marker(model, "Diretoria", Vector3.new(0, 4, 44))
	solid(model, "PisoDiretoria", Vector3.new(18, 1, 12), Vector3.new(0, 0.5, 44), rgb(160, 108, 122), Enum.Material.Fabric)
	local patrol = folder(model, "Folder", "Patrulha")
	for number, position in {
		{ -28, -24 }, { -6, -24 }, { -30, -8 }, { 8, -8 }, { -28, 8 }, { 8, 12 }, { -18, 28 }, { 8, 26 },
		{ 28, -24 }, { 28, -2 }, { 29, 20 },
	} do
		marker(patrol, `Ponto{number}`, Vector3.new(position[1], 3, position[2]))
	end
	model:SetAttribute("AlunosAmbiente", 4)
	local ambient = folder(model, "Folder", "Ambiente")
	for number, position in { { -28, -24 }, { 8, -8 }, { -28, 8 }, { 8, 26 }, { -6, 28 }, { 28, -2 } } do
		marker(ambient, `Ponto{number}`, Vector3.new(position[1], 3, position[2]))
	end
	return model
end

function MapFactory.custom()
	return { Escola = MapFactory.buildEscola, Colegio = MapFactory.buildColegio, Refeitorio = MapFactory.buildRefeitorio }
end

return MapFactory
