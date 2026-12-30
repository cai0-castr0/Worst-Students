--!nonstrict
-- Aparência por papel (M3.3): o professor é reconhecível de longe e os alunos-bot variam.
-- Usa o catálogo de cosméticos, com nomes próprios para não mexer no que o jogador equipou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.CosmeticDefinitions)
local CosmeticModel = require(ReplicatedStorage.Shared.CosmeticModel)

local Uniform = {}

local TEACHER = { "Gravata", "Oculos" }
local BOT_LOOKS = {
	{ "BoneEscolar", "MochilaAzul" },
	{ "Fones", "MochilaVermelha" },
	{ "Oculos", "CapaCaderno" },
	{ "FaixaAtleta" },
	{ "Lapis", "MochilaVermelha" },
	{ "GravataBorboleta", "MochilaAzul" },
}

local function wear(character, id, name)
	local item = Catalog.ById[id]
	local anchor = item and character:FindFirstChild(Catalog.Attachments[item.Slot], true)
	if not anchor then
		return
	end
	local model = CosmeticModel.build(item, anchor.WorldCFrame)
	model.Name = name
	for _, part in model:GetChildren() do
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = part, anchor.Parent
		weld.Parent = part
		part.Anchored = false
	end
	model.Parent = character
end

function Uniform.clear(character)
	for _, child in character:GetChildren() do
		if string.sub(child.Name, 1, 8) == "Uniforme" then
			child:Destroy()
		end
	end
end

function Uniform.teacher(character)
	Uniform.clear(character)
	for index, id in TEACHER do
		wear(character, id, `Uniforme{index}`)
	end
	local head = character:FindFirstChild("Head")
	if head then
		local tag = Instance.new("BillboardGui")
		tag.Name = "UniformePlaca"
		tag.Adornee = head
		tag.Size = UDim2.fromOffset(120, 28)
		tag.StudsOffset = Vector3.new(0, 2.4, 0)
		tag.MaxDistance = 90
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundColor3 = Color3.fromRGB(172, 62, 43)
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.Text = "🍎 PROFESSOR"
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = label
		label.Parent = tag
		tag.Parent = character
	end
end

function Uniform.bot(character, index)
	Uniform.clear(character)
	for slot, id in BOT_LOOKS[(index - 1) % #BOT_LOOKS + 1] do
		wear(character, id, `Uniforme{slot}`)
	end
end

return Uniform
