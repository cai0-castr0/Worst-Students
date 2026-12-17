--!strict
-- Ponto de entrada do cliente: interface, câmera e controles do jogador.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RoundState = require(ReplicatedStorage.Shared.RoundState)

local player = Players.LocalPlayer
print(`[Worst-Students] Cliente iniciado para {player.Name}`)

-- TODO: trocar os prints por uma interface com o estado e o tempo da rodada.
ReplicatedStorage:GetAttributeChangedSignal(RoundState.ATTR_STATE):Connect(function()
	print(`[Rodada] Estado: {ReplicatedStorage:GetAttribute(RoundState.ATTR_STATE)}`)
end)
