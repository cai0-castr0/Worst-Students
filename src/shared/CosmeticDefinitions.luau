--!strict
-- 4.5 — Catálogo de cosméticos. Offset é relativo ao ponto de encaixe na cabeça ou nas costas.
export type Piece = {
	Shape: string?, -- "Block", "Cylinder" ou "Ball" para peças sem malha
	Mesh: { Template: string, TextureId: string? }?,
	Size: Vector3,
	Offset: CFrame,
	Color: Color3,
	Material: string?,
}
export type Item = {
	Id: string,
	Name: string,
	Slot: string,
	Price: number,
	Pieces: { Piece },
	PreviewColor: Color3?,
	Rarity: string?,
	Icon: string?,
	Emote: string?,
}

local SCHOOL_BAG_SIZE = Vector3.new(1.41, 2, 1.44)
local SCHOOL_BAG_OFFSET = CFrame.new(0, -0.05, 0.45) * CFrame.Angles(0, math.pi, 0)
local PENCIL_AT_EAR = CFrame.new(0.62, -0.37, 0.02) * CFrame.Angles(math.rad(12), 0, 0)
local PENCIL_TIP = CFrame.Angles(-math.pi / 2, 0, 0)

local Items: { Item } = {
	{
		Id = "BoneEscolar",
		Rarity = "Comum",
		Name = "Boné escolar",
		Slot = "Chapeu",
		Price = 50,
		Pieces = {
			{
				Mesh = { Template = "SchoolCap" },
				Size = Vector3.new(1.23, 0.83, 1.76),
				Offset = CFrame.new(0, -0.015, -0.28) * CFrame.Angles(math.rad(3), math.pi, 0),
				Color = Color3.fromRGB(52, 98, 196),
			},
		},
	},
	{
		Id = "CoroaDePapel",
		Rarity = "Incomum",
		Name = "Coroa de papel",
		Slot = "Chapeu",
		Price = 80,
		PreviewColor = Color3.fromRGB(219, 178, 63),
		Pieces = {
			{
				Mesh = { Template = "PaperCrown", TextureId = "rbxassetid://92837287395887" },
				Size = Vector3.new(1.27, 0.90, 1.10),
				Offset = CFrame.new(0, 0.38, 0),
				Color = Color3.new(1, 1, 1),
			},
		},
	},
	{
		Id = "Formatura",
		Rarity = "Raro",
		Name = "Chapéu de formatura",
		Slot = "Chapeu",
		Price = 150,
		PreviewColor = Color3.fromRGB(36, 41, 58),
		Pieces = {
			{
				Mesh = { Template = "GraduationCap", TextureId = "rbxassetid://1605213485" },
				Size = Vector3.new(1.81, 0.74, 1.81),
				Offset = CFrame.new(0, 0.13, 0.03),
				Color = Color3.new(1, 1, 1),
			},
		},
	},
	{
		Id = "Lapis",
		Rarity = "Comum",
		Name = "Lápis na orelha",
		Slot = "Chapeu",
		Price = 30,
		Pieces = {
			{
				Mesh = { Template = "PencilCylinder" },
				Size = Vector3.new(0.13, 0.127, 0.978),
				Offset = PENCIL_AT_EAR * CFrame.new(0, 0, 0.04),
				Color = Color3.fromRGB(250, 200, 40),
			},
			{
				Mesh = { Template = "PencilCylinder" },
				Size = Vector3.new(0.13, 0.127, 0.052),
				Offset = PENCIL_AT_EAR * CFrame.new(0, 0, 0.55),
				Color = Color3.fromRGB(151, 156, 167),
				Material = "Metal",
			},
			{
				Mesh = { Template = "PencilCylinder" },
				Size = Vector3.new(0.13, 0.127, 0.067),
				Offset = PENCIL_AT_EAR * CFrame.new(0, 0, 0.61),
				Color = Color3.fromRGB(246, 144, 179),
			},
			{
				Mesh = { Template = "PencilCone" },
				Size = Vector3.new(0.13, 0.18, 0.125),
				Offset = PENCIL_AT_EAR * CFrame.new(0, 0, -0.53) * PENCIL_TIP,
				Color = Color3.fromRGB(255, 204, 153),
			},
			{
				Mesh = { Template = "PencilCone" },
				Size = Vector3.new(0.081, 0.13, 0.075),
				Offset = PENCIL_AT_EAR * CFrame.new(0, 0, -0.58) * PENCIL_TIP,
				Color = Color3.fromRGB(22, 23, 27),
			},
		},
	},
	{
		Id = "MochilaAzul",
		Rarity = "Comum",
		Name = "Mochila azul",
		Slot = "Mochila",
		Price = 60,
		PreviewColor = Color3.fromRGB(60, 120, 210),
		Pieces = {
			{
				Mesh = { Template = "SchoolBag", TextureId = "rbxassetid://727160935" },
				Size = SCHOOL_BAG_SIZE,
				Offset = SCHOOL_BAG_OFFSET,
				Color = Color3.new(1, 1, 1),
			},
		},
	},
	{
		Id = "MochilaVermelha",
		Rarity = "Comum",
		Name = "Mochila vermelha",
		Slot = "Mochila",
		Price = 60,
		PreviewColor = Color3.fromRGB(205, 60, 60),
		Pieces = {
			{
				Mesh = { Template = "SchoolBag", TextureId = "rbxassetid://727160793" },
				Size = SCHOOL_BAG_SIZE,
				Offset = SCHOOL_BAG_OFFSET,
				Color = Color3.new(1, 1, 1),
			},
		},
	},
	{
		Id = "MochilaFoguete",
		Rarity = "Épico",
		Name = "Mochila foguete",
		Slot = "Mochila",
		Price = 200,
		PreviewColor = Color3.fromRGB(145, 155, 165),
		Pieces = {
			{
				Mesh = { Template = "RocketBackpack", TextureId = "rbxassetid://10393970026" },
				Size = Vector3.new(1.69, 1.82, 0.60),
				Offset = CFrame.new(0, -0.07, 0.28) * CFrame.Angles(0, math.pi, 0),
				Color = Color3.new(1, 1, 1),
			},
		},
	},
}

-- Itens feitos só de peças (M8). Offsets relativos ao encaixe: -Z é a frente.
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local function piece(shape, size, offset, color, material): Piece
	return { Shape = shape, Size = size, Offset = offset, Color = color, Material = material }
end
local function block(x, y, z, sx, sy, sz, color, material)
	return piece("Block", Vector3.new(sx, sy, sz), CFrame.new(x, y, z), color, material)
end
local function ball(x, y, z, size, color, material)
	return piece("Ball", Vector3.one * size, CFrame.new(x, y, z), color, material)
end
-- Disco de frente para quem olha (o eixo do cilindro do Roblox é X).
local function disc(x, y, z, diameter, depth, color, material)
	return piece("Cylinder", Vector3.new(depth, diameter, diameter), CFrame.new(x, y, z) * CFrame.Angles(0, math.pi / 2, 0), color, material)
end
local function add(id, name, slot, price, rarity, color, pieces)
	table.insert(Items, { Id = id, Name = name, Slot = slot, Price = price, Rarity = rarity, PreviewColor = color, Pieces = pieces })
end
local function emote(id, name, price, rarity, icon, animation)
	table.insert(Items, { Id = id, Name = name, Slot = "Emote", Price = price, Rarity = rarity, Icon = icon, Emote = animation, Pieces = {} })
end

local dark, white, gold = rgb(32, 34, 42), rgb(240, 242, 245), rgb(240, 196, 70)

add("Oculos", "Óculos redondos", "Rosto", 40, "Comum", dark, {
	disc(-0.25, 0.08, -0.05, 0.42, 0.06, dark),
	disc(0.25, 0.08, -0.05, 0.42, 0.06, dark),
	disc(-0.25, 0.08, -0.08, 0.3, 0.05, rgb(170, 215, 235), "Glass"),
	disc(0.25, 0.08, -0.08, 0.3, 0.05, rgb(170, 215, 235), "Glass"),
	block(0, 0.12, -0.06, 0.16, 0.05, 0.05, dark),
})
add("OculosCiencia", "Óculos de laboratório", "Rosto", 90, "Incomum", rgb(130, 220, 90), {
	block(0, 0.1, -0.06, 1.05, 0.36, 0.07, rgb(150, 230, 130), "Glass"),
	block(0, 0.3, -0.05, 1.12, 0.07, 0.1, rgb(70, 160, 70)),
	block(-0.56, 0.1, 0.28, 0.06, 0.16, 0.75, dark),
	block(0.56, 0.1, 0.28, 0.06, 0.16, 0.75, dark),
})
add("Bigode", "Bigode falso", "Rosto", 35, "Comum", rgb(80, 52, 36), {
	piece("Block", Vector3.new(0.34, 0.11, 0.09), CFrame.new(-0.17, -0.17, -0.06) * CFrame.Angles(0, 0, math.rad(14)), rgb(80, 52, 36)),
	piece("Block", Vector3.new(0.34, 0.11, 0.09), CFrame.new(0.17, -0.17, -0.06) * CFrame.Angles(0, 0, math.rad(-14)), rgb(80, 52, 36)),
})
add("NarizPalhaco", "Nariz de palhaço", "Rosto", 120, "Raro", rgb(220, 50, 50), {
	ball(0, -0.03, -0.14, 0.32, rgb(225, 45, 45)),
})
add("Fones", "Fones de ouvido", "Chapeu", 110, "Raro", rgb(90, 80, 200), {
	block(0, 0.06, 0, 1.36, 0.12, 0.22, dark),
	block(-0.66, -0.25, 0, 0.1, 0.6, 0.18, dark),
	block(0.66, -0.25, 0, 0.1, 0.6, 0.18, dark),
	piece("Cylinder", Vector3.new(0.26, 0.62, 0.62), CFrame.new(-0.7, -0.62, 0), rgb(110, 90, 230)),
	piece("Cylinder", Vector3.new(0.26, 0.62, 0.62), CFrame.new(0.7, -0.62, 0), rgb(110, 90, 230)),
})
add("Cozinheiro", "Chapéu de cozinheiro", "Chapeu", 100, "Incomum", white, {
	piece("Cylinder", Vector3.new(0.45, 1.1, 1.1), CFrame.new(0, 0.18, 0) * CFrame.Angles(0, 0, math.pi / 2), white, "Fabric"),
	ball(0, 0.75, 0, 1, white, "Fabric"),
	ball(-0.3, 0.65, 0.1, 0.7, white, "Fabric"),
	ball(0.3, 0.65, -0.1, 0.7, white, "Fabric"),
})
add("FaixaAtleta", "Faixa de atleta", "Chapeu", 45, "Comum", rgb(225, 70, 60), {
	block(0, -0.28, -0.63, 1.28, 0.22, 0.06, rgb(225, 70, 60), "Fabric"),
	block(0, -0.28, 0.63, 1.28, 0.22, 0.06, rgb(225, 70, 60), "Fabric"),
	block(-0.63, -0.28, 0, 0.06, 0.22, 1.28, rgb(225, 70, 60), "Fabric"),
	block(0.63, -0.28, 0, 0.06, 0.22, 1.28, rgb(225, 70, 60), "Fabric"),
	block(0, -0.28, -0.67, 0.3, 0.1, 0.05, white),
})
add("MochilaDino", "Mochila de dinossauro", "Mochila", 260, "Épico", rgb(90, 180, 80), {
	block(0, -0.1, 0.4, 1.3, 1.6, 0.8, rgb(90, 180, 80)),
	ball(0, 0.85, 0.45, 0.8, rgb(100, 195, 90)),
	ball(-0.18, 0.98, 0.1, 0.17, dark),
	ball(0.18, 0.98, 0.1, 0.17, dark),
	block(0, 0.5, 0.95, 0.2, 0.3, 0.3, gold),
	block(0, 0.05, 0.95, 0.2, 0.3, 0.3, gold),
	block(0, -0.4, 0.95, 0.2, 0.3, 0.3, gold),
	block(0, -0.9, 0.75, 0.45, 0.4, 0.7, rgb(90, 180, 80)),
})
add("MochilaAquario", "Mochila-aquário", "Mochila", 320, "Lendário", rgb(80, 180, 220), {
	block(0, -0.05, 0.45, 1.35, 1.6, 0.85, rgb(130, 210, 240), "Glass"),
	block(0, 0.82, 0.45, 1.45, 0.16, 0.95, gold, "Metal"),
	block(0, -0.92, 0.45, 1.45, 0.16, 0.95, gold, "Metal"),
	ball(-0.25, 0.1, 0.92, 0.32, rgb(250, 140, 50), "Neon"),
	block(-0.45, 0.1, 0.92, 0.14, 0.22, 0.06, rgb(250, 140, 50), "Neon"),
	ball(0.28, -0.4, 0.92, 0.24, rgb(250, 90, 120), "Neon"),
	ball(0.2, 0.45, 0.92, 0.12, white, "Neon"),
})
add("CapaCaderno", "Capa de caderno", "Mochila", 75, "Incomum", rgb(80, 120, 220), {
	block(0, -0.45, 0.22, 1.55, 2.2, 0.1, rgb(80, 120, 220), "Fabric"),
	block(0, -0.15, 0.29, 1, 0.55, 0.05, white),
	block(-0.6, -0.45, 0.29, 0.08, 2.2, 0.05, rgb(225, 70, 60)),
})
add("GravataBorboleta", "Gravata borboleta", "Pescoco", 50, "Comum", rgb(225, 70, 60), {
	piece("Block", Vector3.new(0.32, 0.26, 0.1), CFrame.new(-0.2, -0.22, -0.55) * CFrame.Angles(0, 0, math.rad(14)), rgb(225, 70, 60)),
	piece("Block", Vector3.new(0.32, 0.26, 0.1), CFrame.new(0.2, -0.22, -0.55) * CFrame.Angles(0, 0, math.rad(-14)), rgb(225, 70, 60)),
	ball(0, -0.22, -0.57, 0.17, rgb(150, 40, 35)),
})
add("Gravata", "Gravata de diretor", "Pescoco", 80, "Incomum", rgb(40, 90, 160), {
	block(0, -0.18, -0.55, 0.26, 0.2, 0.1, rgb(30, 70, 130)),
	block(0, -0.7, -0.55, 0.24, 0.85, 0.07, rgb(40, 90, 160), "Fabric"),
	block(0, -0.55, -0.59, 0.25, 0.07, 0.05, gold),
	block(0, -0.85, -0.59, 0.25, 0.07, 0.05, gold),
})
add("Apito", "Apito de treinador", "Pescoco", 130, "Raro", gold, {
	block(-0.24, -0.3, -0.54, 0.06, 0.75, 0.05, rgb(225, 70, 60)),
	block(0.24, -0.3, -0.54, 0.06, 0.75, 0.05, rgb(225, 70, 60)),
	piece("Cylinder", Vector3.new(0.3, 0.26, 0.26), CFrame.new(0, -0.72, -0.62), gold, "Metal"),
	block(0.2, -0.68, -0.62, 0.2, 0.12, 0.14, gold, "Metal"),
})
emote("Acenar", "Acenar", 40, "Comum", "👋", "rbxassetid://507770239")
emote("Rir", "Gargalhada", 70, "Incomum", "😂", "rbxassetid://507770818")
emote("Comemorar", "Comemorar", 90, "Incomum", "🎉", "rbxassetid://507770677")
emote("Dancar", "Dancinha", 180, "Raro", "🕺", "rbxassetid://507771019")

local ById: { [string]: Item } = {}
for _, item in Items do
	ById[item.Id] = item
end

return {
	Items = Items,
	ById = ById,
	Slots = { "Chapeu", "Rosto", "Pescoco", "Mochila", "Emote" },
	SlotNames = { Chapeu = "Chapéu", Rosto = "Rosto", Pescoco = "Pescoço", Mochila = "Mochila", Emote = "Emote" },
	Attachments = { Chapeu = "HatAttachment", Rosto = "FaceFrontAttachment", Pescoco = "NeckAttachment", Mochila = "BodyBackAttachment" },
	Rarities = {
		Comum = Color3.fromRGB(190, 196, 204),
		Incomum = Color3.fromRGB(120, 205, 120),
		Raro = Color3.fromRGB(90, 165, 240),
		["Épico"] = Color3.fromRGB(185, 120, 240),
		["Lendário"] = Color3.fromRGB(255, 190, 60),
		["Mítico"] = Color3.fromRGB(255, 90, 120),
	},
}
