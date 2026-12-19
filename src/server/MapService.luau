--!strict
-- Usa a sala existente do Studio ou constrói um mapa simples para novos places.
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local LobbyService = require(script.Parent.LobbyService)
local MapFactory = require(script.Parent.MapFactory)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local MapService = {}
local templates: { [string]: Model } = {}
local activeMap: Model? = nil

local function makePart(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function marker(parent: Instance, name: string, position: Vector3): Part
	local part = makePart(parent, name, Vector3.new(2, 1, 2), position, Color3.new(1, 1, 1))
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	return part
end

local function createFallback(): Model
	local model = Instance.new("Model")
	model.Name = "SalaDeAula"
	makePart(model, "Piso", Vector3.new(48, 1, 40), Vector3.new(0, 0.5, 0), Color3.fromRGB(218, 185, 130))
	makePart(
		model,
		"Frente",
		Vector3.new(48, 14, 1),
		Vector3.new(0, 7.5, -19.5),
		Color3.fromRGB(249, 225, 174)
	)
	makePart(
		model,
		"Esquerda",
		Vector3.new(1, 14, 40),
		Vector3.new(-23.5, 7.5, 0),
		Color3.fromRGB(243, 217, 161)
	)
	makePart(
		model,
		"Direita",
		Vector3.new(1, 14, 40),
		Vector3.new(23.5, 7.5, 0),
		Color3.fromRGB(243, 217, 161)
	)
	makePart(model, "Fundo", Vector3.new(48, 14, 1), Vector3.new(0, 7.5, 19.5), Color3.fromRGB(249, 225, 174))
	makePart(model, "Lousa", Vector3.new(19, 7, 0.5), Vector3.new(0, 9, -18.7), Color3.fromRGB(38, 95, 78))
	makePart(
		model,
		"MesaProfessor",
		Vector3.new(8, 3, 3),
		Vector3.new(0, 2.5, -13),
		Color3.fromRGB(146, 92, 56)
	)
	local desks = Instance.new("Folder")
	desks.Name = "Carteiras"
	desks.Parent = model
	for row = 1, 3 do
		for col = 1, 3 do
			local x, z = (col - 2) * 12, -5 + (row - 1) * 8
			local desk = Instance.new("Model")
			desk.Name = `Carteira_{row}_{col}`
			desk.Parent = desks
			makePart(
				desk,
				"Tampo",
				Vector3.new(5, 0.4, 2.8),
				Vector3.new(x, 3.7, z),
				Color3.fromRGB(195, 142, 83)
			)
			for _, dx in { -2, 2 } do
				for _, dz in { -1, 1 } do
					makePart(
						desk,
						"Pe",
						Vector3.new(0.25, 2.6, 0.25),
						Vector3.new(x + dx, 2.3, z + dz),
						Color3.fromRGB(90, 111, 116)
					)
				end
			end
			makePart(
				desk,
				"Assento",
				Vector3.new(2.5, 0.3, 2.1),
				Vector3.new(x, 2.5, z + 3.3),
				Color3.fromRGB(92, 153, 178)
			)
			makePart(
				desk,
				"Encosto",
				Vector3.new(2.5, 2, 0.25),
				Vector3.new(x, 3.5, z + 4.25),
				Color3.fromRGB(92, 153, 178)
			)
		end
	end
	return model
end

local function ensureStructure(model: Model)
	local spawns = model:FindFirstChild("Spawns") or Instance.new("Folder")
	spawns.Name = "Spawns"
	spawns.Parent = model
	if not spawns:FindFirstChild("Professor") then
		marker(spawns, "Professor", Vector3.new(0, 4, -16))
	end
	for index = 1, 6 do
		if not spawns:FindFirstChild(`Aluno{index}`) then
			local col = (index - 1) % 3
			local row = math.floor((index - 1) / 3)
			marker(spawns, `Aluno{index}`, Vector3.new((col - 1) * 12, 4, -1.5 + row * 8))
		end
	end
	if not model:FindFirstChild("Entrada", true) then
		local center, size = model:GetBoundingBox()
		marker(model, "Entrada", Vector3.new(center.X + 7, 4, center.Z + size.Z / 2 - 2.5))
	end
	if not model:FindFirstChild("Diretoria") then
		marker(model, "Diretoria", Vector3.new(0, 4, 34))
	end
	if not model:FindFirstChild("PisoDiretoria") then
		makePart(
			model,
			"PisoDiretoria",
			Vector3.new(16, 1, 12),
			Vector3.new(0, 0.5, 34),
			Color3.fromRGB(206, 181, 147)
		)
	end
end

function MapService.prepare()
	local maps = ServerStorage:FindFirstChild("Maps") or Instance.new("Folder")
	maps.Name = "Maps"
	maps.Parent = ServerStorage
	local existing = maps:FindFirstChild("SalaDeAula")
	if not existing then
		local original = Workspace:FindFirstChild("SalaDeAula")
		if original and original:IsA("Model") then
			existing = original
		else
			existing = createFallback()
		end
		existing.Parent = maps
	end
	assert(existing:IsA("Model"), "SalaDeAula precisa ser um Model")
	for _, spec in MapFactory.specs() do
		if not maps:FindFirstChild(spec.Name) then
			MapFactory.build(spec).Parent = maps
		end
	end
	for _, child in maps:GetChildren() do
		if child:IsA("Model") then
			ensureStructure(child)
			templates[child.Name] = child
		end
	end
	LobbyService.build()
end

-- Mapas válidos (com Spawns/Professor e Lousa), respeitando Config.ALLOWED_MAPS.
function MapService.names(): { string }
	local result = {}
	for name, model in templates do
		local allowed = true
		if Config.ALLOWED_MAPS then
			allowed = table.find(Config.ALLOWED_MAPS, name) ~= nil
		end
		local spawns = model:FindFirstChild("Spawns")
		if allowed and spawns and spawns:FindFirstChild("Professor") and model:FindFirstChild("Lousa", true) then
			table.insert(result, name)
		end
	end
	table.sort(result)
	return result
end

function MapService.load(name: string?): Model
	local source = (name and templates[name]) or templates.SalaDeAula
	assert(source, "Mapa não preparado")
	local map = source:Clone()
	map.Name = "MapaAtivo"
	map:SetAttribute("Mapa", source.Name)
	map.Parent = Workspace
	activeMap = map
	return map
end

function MapService.unload()
	if activeMap then
		activeMap:Destroy()
		activeMap = nil
	end
end

function MapService.teleport(player: Player, position: Vector3)
	local character = player.Character
	if character then
		character:PivotTo(CFrame.new(position))
	end
end

function MapService.lobby(player: Player)
	MapService.teleport(player, LobbyService.spawnPosition())
end

function MapService.spawn(player: Player, role: string, index: number)
	if not activeMap then
		return
	end
	local spawns = activeMap:FindFirstChild("Spawns")
	local point = spawns
		and spawns:FindFirstChild(if role == "Professor" then "Professor" else `Aluno{index}`)
	if point and point:IsA("BasePart") then
		MapService.teleport(player, point.Position)
	end
end

function MapService.office(player: Player)
	local point = activeMap and activeMap:FindFirstChild("Diretoria")
	if point and point:IsA("BasePart") then
		MapService.teleport(player, point.Position)
	end
end

return MapService
