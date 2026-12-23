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

-- Visual geral: cores mais vivas, brilho suave e névoa leve (criado uma vez).
local function styleLighting()
	local Lighting = game:GetService("Lighting")
	if Lighting:FindFirstChild("EstiloWorstStudents") then
		return
	end
	local marker = Instance.new("BoolValue")
	marker.Name = "EstiloWorstStudents"
	marker.Parent = Lighting
	Lighting.ClockTime = 14.6
	Lighting.Brightness = 2.1
	Lighting.ExposureCompensation = -0.05
	Lighting.Ambient = Color3.fromRGB(134, 132, 127)
	Lighting.OutdoorAmbient = Color3.fromRGB(151, 149, 143)
	Lighting.EnvironmentDiffuseScale = 0.2
	Lighting.EnvironmentSpecularScale = 0.28
	local function effect(className, properties)
		local instance = Lighting:FindFirstChildOfClass(className) or Instance.new(className)
		for key, value in properties do
			instance[key] = value
		end
		instance.Parent = Lighting
	end
	effect("ColorCorrectionEffect", { Contrast = 0.11, Saturation = 0.11, TintColor = Color3.fromRGB(255, 249, 239) })
	effect("BloomEffect", { Intensity = 0.2, Size = 24, Threshold = 1.75 })
	effect("SunRaysEffect", { Intensity = 0.05, Spread = 0.2 })
	effect("Atmosphere", { Density = 0.12, Offset = 0.2, Haze = 0.18, Color = Color3.fromRGB(214, 222, 226) })
end

function MapService.prepare()
	styleLighting()
	local maps = ServerStorage:FindFirstChild("Maps") or Instance.new("Folder")
	maps.Name = "Maps"
	maps.Parent = ServerStorage
	local existing = maps:FindFirstChild("SalaDeAula")
	if not existing then
		local original = Workspace:FindFirstChild("SalaDeAula")
		if original and original:IsA("Model") then
			existing = original
		else
			existing = MapFactory.buildSalaDeAula()
		end
		existing.Parent = maps
	end
	assert(existing:IsA("Model"), "SalaDeAula precisa ser um Model")
	for _, spec in MapFactory.specs() do
		if not maps:FindFirstChild(spec.Name) then
			MapFactory.build(spec).Parent = maps
		end
	end
	for name, build in MapFactory.custom() do
		if not maps:FindFirstChild(name) then
			build().Parent = maps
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

function MapService.active()
	return activeMap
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
	local stage = activeMap:GetAttribute("Fase")
	local spawns = (stage and stage > 1 and activeMap:FindFirstChild(`Spawns{stage}`)) or activeMap:FindFirstChild("Spawns")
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
