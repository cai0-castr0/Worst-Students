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
}

local SCHOOL_BAG_SIZE = Vector3.new(1.41, 2, 1.44)
local SCHOOL_BAG_OFFSET = CFrame.new(0, -0.05, 0.45) * CFrame.Angles(0, math.pi, 0)
local PENCIL_AT_EAR = CFrame.new(0.62, -0.37, 0.02) * CFrame.Angles(math.rad(12), 0, 0)
local PENCIL_TIP = CFrame.Angles(-math.pi / 2, 0, 0)

local Items: { Item } = {
	{
		Id = "BoneEscolar",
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

local ById: { [string]: Item } = {}
for _, item in Items do
	ById[item.Id] = item
end

return {
	Items = Items,
	ById = ById,
	Slots = { "Chapeu", "Mochila" },
	SlotNames = { Chapeu = "Chapéu", Mochila = "Mochila" },
}
