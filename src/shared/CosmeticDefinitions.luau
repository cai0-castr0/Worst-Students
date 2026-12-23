--!strict
-- 4.5 — Catálogo de cosméticos. Offset é relativo ao ponto de encaixe na cabeça ou nas costas.
export type Piece = {
	Shape: string?, -- "Block", "Cylinder" ou "Ball" para peças sem malha
	Mesh: { Template: string, TextureId: string }?,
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

local UP = CFrame.Angles(0, 0, math.rad(90)) -- cilindros do Roblox ficam deitados no eixo X
local SCHOOL_BAG_SIZE = Vector3.new(1.41, 2, 1.44)
local SCHOOL_BAG_OFFSET = CFrame.new(0, -0.05, 0.45) * CFrame.Angles(0, math.pi, 0)

local Items: { Item } = {
	{
		Id = "BoneEscolar",
		Name = "Boné escolar",
		Slot = "Chapeu",
		Price = 50,
		Pieces = {
			{
				Shape = "Ball",
				Size = Vector3.new(1.3, 0.8, 1.3),
				Offset = CFrame.new(0, 0.15, 0),
				Color = Color3.fromRGB(52, 98, 196),
			},
			{
				Shape = "Block",
				Size = Vector3.new(1.1, 0.1, 0.8),
				Offset = CFrame.new(0, 0, -0.75),
				Color = Color3.fromRGB(52, 98, 196),
			},
		},
	},
	{
		Id = "CoroaDePapel",
		Name = "Coroa de papel",
		Slot = "Chapeu",
		Price = 80,
		Pieces = {
			{
				Shape = "Cylinder",
				Size = Vector3.new(0.5, 1.3, 1.3),
				Offset = CFrame.new(0, 0.2, 0) * UP,
				Color = Color3.fromRGB(255, 214, 70),
			},
			{
				Shape = "Block",
				Size = Vector3.new(0.25, 0.35, 0.25),
				Offset = CFrame.new(0, 0.6, -0.55) * CFrame.Angles(0, 0, math.rad(45)),
				Color = Color3.fromRGB(255, 214, 70),
			},
			{
				Shape = "Block",
				Size = Vector3.new(0.25, 0.35, 0.25),
				Offset = CFrame.new(0.5, 0.6, 0.25) * CFrame.Angles(0, 0, math.rad(45)),
				Color = Color3.fromRGB(255, 214, 70),
			},
			{
				Shape = "Block",
				Size = Vector3.new(0.25, 0.35, 0.25),
				Offset = CFrame.new(-0.5, 0.6, 0.25) * CFrame.Angles(0, 0, math.rad(45)),
				Color = Color3.fromRGB(255, 214, 70),
			},
		},
	},
	{
		Id = "Formatura",
		Name = "Chapéu de formatura",
		Slot = "Chapeu",
		Price = 150,
		Pieces = {
			{
				Shape = "Cylinder",
				Size = Vector3.new(0.5, 1.2, 1.2),
				Offset = CFrame.new(0, 0.15, 0) * UP,
				Color = Color3.fromRGB(30, 30, 36),
			},
			{
				Shape = "Block",
				Size = Vector3.new(1.8, 0.1, 1.8),
				Offset = CFrame.new(0, 0.45, 0) * CFrame.Angles(0, math.rad(45), 0),
				Color = Color3.fromRGB(30, 30, 36),
			},
			{
				Shape = "Block",
				Size = Vector3.new(0.08, 0.7, 0.08),
				Offset = CFrame.new(0.7, 0.15, 0),
				Color = Color3.fromRGB(255, 201, 60),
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
				Shape = "Cylinder",
				Size = Vector3.new(1.4, 0.2, 0.2),
				Offset = CFrame.new(0.65, -0.3, 0) * CFrame.Angles(0, math.rad(90), 0),
				Color = Color3.fromRGB(250, 200, 40),
			},
			{
				Shape = "Ball",
				Size = Vector3.new(0.22, 0.22, 0.22),
				Offset = CFrame.new(0.65, -0.3, -0.72),
				Color = Color3.fromRGB(235, 140, 150),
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
		Pieces = {
			{
				Shape = "Cylinder",
				Size = Vector3.new(1.8, 0.6, 0.6),
				Offset = CFrame.new(-0.4, 0, 0.4) * UP,
				Color = Color3.fromRGB(200, 205, 215),
				Material = "Metal",
			},
			{
				Shape = "Cylinder",
				Size = Vector3.new(1.8, 0.6, 0.6),
				Offset = CFrame.new(0.4, 0, 0.4) * UP,
				Color = Color3.fromRGB(200, 205, 215),
				Material = "Metal",
			},
			{
				Shape = "Ball",
				Size = Vector3.new(0.5, 0.5, 0.5),
				Offset = CFrame.new(-0.4, -1, 0.4),
				Color = Color3.fromRGB(255, 140, 40),
				Material = "Neon",
			},
			{
				Shape = "Ball",
				Size = Vector3.new(0.5, 0.5, 0.5),
				Offset = CFrame.new(0.4, -1, 0.4),
				Color = Color3.fromRGB(255, 140, 40),
				Material = "Neon",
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
