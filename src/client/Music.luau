--!nonstrict
-- Música por momento (M4.7): lobby, partida e segundos finais. Volume separado dos efeitos.
-- Sem ID em Config.MUSIC a faixa fica em silêncio.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Music = {}
local BASE = 0.35
local level = 1
local tracks = {}
local current = nil
local output = nil

local function target(track)
	return if track == current then BASE * level else 0
end

local function apply(seconds)
	for _, track in tracks do
		local volume = target(track)
		if volume > 0 and not track.IsPlaying then
			track:Play()
		end
		local tween = TweenService:Create(track, TweenInfo.new(seconds), { Volume = volume })
		tween.Completed:Once(function()
			if target(track) == 0 then
				track:Stop()
			end
		end)
		tween:Play()
	end
end

local function moment()
	if ReplicatedStorage:GetAttribute("RoundState") ~= "Playing" then
		return "Lobby"
	end
	return if (ReplicatedStorage:GetAttribute("RoundTimeLeft") or 99) <= 30 then "Final" else "Partida"
end

local function refresh()
	local wanted = tracks[moment()]
	if wanted ~= current then
		current = wanted
		apply(1.2)
	end
end

function Music.setVolume(value)
	level = value
	apply(0.2)
end

function Music.start()
	for name, id in Config.MUSIC do
		if id ~= "" then
			if not output then
				output = Instance.new("AudioDeviceOutput")
				output.Name = "WorstStudentsMusica"
				output.Parent = SoundService
			end
			local source = Instance.new("AudioPlayer")
			source.Name = "Musica" .. name
			source.Asset = id
			source.Looping = true
			source.Volume = 0
			source.Parent = SoundService
			local wire = Instance.new("Wire")
			wire.SourceInstance, wire.TargetInstance = source, output
			wire.Parent = source
			tracks[name] = source
		end
	end
	ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(refresh)
	ReplicatedStorage:GetAttributeChangedSignal("RoundTimeLeft"):Connect(refresh)
	refresh()
end

return Music
