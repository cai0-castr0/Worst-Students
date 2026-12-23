--!strict
local Catalog = require(script.Parent.CosmeticDefinitions)
local meshTemplates = script.Parent:WaitForChild("CosmeticMeshes")

local CosmeticModel = {}

-- O catálogo define a geometria usada tanto na loja quanto no personagem.
function CosmeticModel.build(item: Catalog.Item, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Cosmetico_" .. item.Slot
	model:SetAttribute("Cosmetico", item.Id)
	for index, spec in item.Pieces do
		local part: BasePart
		if spec.Mesh then
			local template = meshTemplates:FindFirstChild(spec.Mesh.Template)
			assert(template and template:IsA("MeshPart"), "Malha de cosmético ausente: " .. spec.Mesh.Template)
			local meshPart = template:Clone()
			meshPart.TextureID = spec.Mesh.TextureId or ""
			part = meshPart
		else
			local primitive = Instance.new("Part")
			primitive.Shape = Enum.PartType[spec.Shape or "Block"]
			primitive.TopSurface, primitive.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			part = primitive
		end
		part.Name = "Peca" .. index
		part.Size = spec.Size
		part.Color = spec.Color
		part.Material = if spec.Material then Enum.Material[spec.Material] else Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Massless = true
		part.CastShadow = false
		part.CFrame = origin * spec.Offset
		part.Parent = model
	end
	return model
end

return CosmeticModel
