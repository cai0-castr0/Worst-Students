--!nonstrict
-- Sons locais: cada jogador controla seu próprio volume.
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local SoundPlayer = {}
local output = Instance.new("AudioDeviceOutput")
output.Name = "WorstStudentsOutput"
output.Parent = SoundService
local sources = {}
local volume = 1
local gains = { TeacherStep = 0.58, DoorOpen = 0.7, EventWarning = 0.55 }

local listener = Instance.new("AudioListener")
listener.Name = "OuvirPassosProfessor"
listener.AudioInteractionGroup = "WorstStudentsTeacher"
listener.PositionType = Enum.ListenerPositionType.Instance
listener.Parent = SoundService
local function attachListener()
	listener.PositionInstance = Workspace.CurrentCamera
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(attachListener)
attachListener()

local emitter = Instance.new("AudioEmitter")
emitter.Name = "PassosProfessor"
emitter.AudioInteractionGroup = listener.AudioInteractionGroup
emitter.PositionType = Enum.EmitterPositionType.Instance
emitter.Parent = SoundService
local stepRange = Config.TEACHER_CUE_DISTANCE
emitter:SetDistanceAttenuation({ [0] = 1, [stepRange / 3] = 0.72, [stepRange * 2 / 3] = 0.38, [stepRange] = 0 })

local function wireBetween(source, target)
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = target
	wire.Parent = source
end
wireBetween(listener, output)

for name, asset in Config.SOUNDS do
	local source = Instance.new("AudioPlayer")
	source.Name = "WorstStudents" .. name
	source.Asset = asset
	source.Volume = volume * (gains[name] or 1)
	source.Parent = SoundService
	wireBetween(source, if name == "TeacherStep" then emitter else output)
	sources[name] = source
end

function SoundPlayer.play(name)
	local source = sources[name]
	if source and volume > 0 then
		source:Stop()
		source.TimePosition = 0
		source:Play()
	end
end

function SoundPlayer.teacherStep(root, pitch)
	if not root then
		sources.TeacherStep:Stop()
		emitter.PositionInstance = nil
	elseif volume > 0 then
		emitter.PositionInstance = root
		sources.TeacherStep.PlaybackSpeed = pitch
		SoundPlayer.play("TeacherStep")
	end
end

function SoundPlayer.stop(name)
	if sources[name] then
		sources[name]:Stop()
	end
end

function SoundPlayer.setVolume(value)
	volume = math.clamp(value, 0, 1)
	for name, source in sources do
		source.Volume = volume * (gains[name] or 1)
	end
end

return SoundPlayer
