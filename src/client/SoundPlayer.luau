--!nonstrict
-- Sons locais: cada jogador controla seu próprio volume.
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local SoundPlayer = {}
local output = Instance.new("AudioDeviceOutput")
output.Name = "WorstStudentsOutput"
output.Parent = SoundService
local sources = {}
local volume = 1

for name, asset in Config.SOUNDS do
	local source = Instance.new("AudioPlayer")
	source.Name = "WorstStudents" .. name
	source.Asset = asset
	source.Volume = volume
	source.Parent = SoundService
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = output
	wire.Parent = source
	sources[name] = source
end

function SoundPlayer.play(name)
	local source = sources[name]
	if source and volume > 0 then
		source:Stop()
		source:Play()
	end
end

function SoundPlayer.setVolume(value)
	volume = math.clamp(value, 0, 1)
	for _, source in sources do
		source.Volume = volume
	end
end

return SoundPlayer
