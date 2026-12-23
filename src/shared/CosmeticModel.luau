--!strict
local Catalog = require(script.Parent.CosmeticDefinitions)

local CosmeticModel = {}

-- O catálogo define a geometria usada tanto na loja quanto no personagem.
function CosmeticModel.build(item: Catalog.Item, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Cosmetico_" .. item.Slot
	model:SetAttribute("Cosmetico", item.Id)
	for index, spec in item.Pieces do
		local part = Instance.new("Part")
		part.Name = "Peca" .. index
		part.Shape = Enum.PartType[spec.Shape]
		part.Size = spec.Size
		part.Color = spec.Color
		part.Material = if spec.Material then Enum.Material[spec.Material] else Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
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
