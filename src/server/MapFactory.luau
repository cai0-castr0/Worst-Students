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

return MapFactory
