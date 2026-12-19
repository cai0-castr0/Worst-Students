--!nonstrict
-- 4.5 Cosméticos e 4.6 Loja. O cliente só pede; o servidor confere item, saldo e posse,
-- salva a compra e monta o cosmético no personagem (visível para todos).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CosmeticDefinitions = require(ReplicatedStorage.Shared.CosmeticDefinitions)
local DataService = require(script.Parent.DataService)
local ProgressService = require(script.Parent.ProgressService)
local AnalyticsTracker = require(script.Parent.AnalyticsTracker)

local ShopService = {}
local lastRequest = {} -- [player] = os.clock() do último pedido

local remote = Instance.new("RemoteFunction")
remote.Name = "Loja"
remote.Parent = ReplicatedStorage

local ATTACH = { Chapeu = "HatAttachment", Mochila = "BodyBackAttachment" }

-- Replica posse e equipamento em atributos (a interface da loja só lê).
local function publish(player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local owned = {}
	for id in data.Owned do
		if CosmeticDefinitions.ById[id] then
			table.insert(owned, id)
		end
	end
	table.sort(owned)
	player:SetAttribute("Cosmeticos", table.concat(owned, ","))
	for _, slot in CosmeticDefinitions.Slots do
		player:SetAttribute("Equipado_" .. slot, data.Equipped[slot])
	end
end

local function build(item, anchor)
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
		-- Não atrapalha física, toque nem os raios do flagra.
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Massless = true
		part.CastShadow = false
		part.CFrame = anchor.WorldCFrame * spec.Offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = anchor.Parent
		weld.Parent = part
		part.Parent = model
	end
	return model
end

-- Monta os cosméticos equipados no personagem (substitui os anteriores).
function ShopService.apply(player)
	local character = player.Character
	local data = DataService.get(player)
	if not character or not data then
		return
	end
	for _, slot in CosmeticDefinitions.Slots do
		local old = character:FindFirstChild("Cosmetico_" .. slot)
		if old then
			old:Destroy()
		end
		local item = CosmeticDefinitions.ById[data.Equipped[slot] or ""]
		local anchor = character:FindFirstChild(ATTACH[slot], true)
		if item and anchor and anchor:IsA("Attachment") then
			build(item, anchor).Parent = character
		end
	end
end

local function reply(player, ok, message)
	publish(player)
	return { Ok = ok, Message = message, Coins = (DataService.get(player) or {}).Coins }
end

function ShopService.request(player, action, id)
	local now = os.clock()
	if now - (lastRequest[player] or 0) < 0.3 then
		return { Ok = false, Message = "Calma, um pedido por vez." }
	end
	lastRequest[player] = now
	local data = DataService.get(player)
	if not data then
		return { Ok = false, Message = "Seu progresso ainda está carregando." }
	end
	if action == "Desequipar" then
		if type(id) ~= "string" or not ATTACH[id] then
			return reply(player, false, "Espaço inválido.")
		end
		DataService.update(player, function(profile)
			profile.Equipped[id] = nil
		end)
		ShopService.apply(player)
		return reply(player, true, "Removido.")
	end
	local item = type(id) == "string" and CosmeticDefinitions.ById[id]
	if not item then
		return reply(player, false, "Item inexistente.")
	end
	if action == "Comprar" then
		if data.Owned[item.Id] then
			return reply(player, false, "Você já tem este item.")
		end
		-- Sem perfil salvo a compra sumiria ao sair; melhor bloquear.
		if not DataService.isPersistent(player) then
			return reply(player, false, "Não foi possível acessar seu progresso. Tente mais tarde.")
		end
		if data.Coins < item.Price then
			return reply(player, false, `Faltam {item.Price - data.Coins} moedas.`)
		end
		DataService.update(player, function(profile)
			profile.Coins -= item.Price
			profile.Owned[item.Id] = true
			profile.Equipped[item.Slot] = item.Id
		end)
		ProgressService.sync(player)
		ShopService.apply(player)
		AnalyticsTracker.coinsSpent(player, item.Price, data.Coins, item.Id)
		task.spawn(DataService.save, player, false)
		return reply(player, true, `Você comprou {item.Name}!`)
	elseif action == "Equipar" then
		if not data.Owned[item.Id] then
			return reply(player, false, "Compre o item antes de equipar.")
		end
		DataService.update(player, function(profile)
			profile.Equipped[item.Slot] = item.Id
		end)
		ShopService.apply(player)
		return reply(player, true, `{item.Name} equipado.`)
	end
	return reply(player, false, "Pedido inválido.")
end

function ShopService.start()
	remote.OnServerInvoke = ShopService.request
	DataService.onLoaded(function(player)
		publish(player)
		local function onCharacter(character)
			local head = character:WaitForChild("Head", 10)
			if head then
				head:WaitForChild("HatAttachment", 5)
			end
			ShopService.apply(player)
		end
		player.CharacterAdded:Connect(onCharacter)
		if player.Character then
			task.spawn(onCharacter, player.Character)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
end

return ShopService
