--!nonstrict
-- Pistas locais, calculadas a partir do movimento real do professor humano ou bot.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local SoundPlayer = require(script.Parent.SoundPlayer)
local TeacherPresence = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.RespectCanCollide = true

local function shadowLayer(name, size, transparency)
	local shadow = Instance.new("Part")
	shadow.Name = name
	shadow.Shape = Enum.PartType.Cylinder
	shadow.Size = size
	shadow.Color = Color3.fromRGB(23, 28, 38)
	shadow.Anchored = true
	shadow.CanCollide, shadow.CanTouch, shadow.CanQuery = false, false, false
	shadow.CastShadow = false
	shadow.Transparency = transparency
	return shadow
end

local outer = shadowLayer("SombraProfessor", Vector3.new(0.015, 2.85, 3.45), 0.77)
local inner = shadowLayer("CentroSombraProfessor", Vector3.new(0.015, 1.95, 2.62), 0.62)
local flat = CFrame.Angles(0, 0, math.pi / 2)
local rise = Vector3.new(0, 1.4, 0)
local down = Vector3.new(0, -5.5, 0)
local lastRoot, lastPosition
local distanceSinceStep = 0
local nextStep = 0
local lowerPitch = false

function TeacherPresence.clear()
	if lastRoot then
		SoundPlayer.teacherStep(nil)
	end
	lastRoot, lastPosition = nil, nil
	distanceSinceStep, nextStep = 0, 0
	outer.Parent, inner.Parent = nil, nil
end

function TeacherPresence.update(studentRoot, teacherRoot)
	local map = Workspace:FindFirstChild("MapaAtivo")
	if not map or not teacherRoot then
		TeacherPresence.clear()
		return
	end
	local position = teacherRoot.Position
	local delta = position - studentRoot.Position
	if delta.Magnitude >= Config.TEACHER_CUE_DISTANCE then
		TeacherPresence.clear()
		return
	end
	rayParams.FilterDescendantsInstances = { map }
	local floor = Workspace:Raycast(position, down, rayParams)
	if not floor or floor.Normal.Y < 0.9 or Workspace:Raycast(studentRoot.Position + rise, delta, rayParams) then
		TeacherPresence.clear()
		return
	end

	local fade = math.clamp((Config.TEACHER_CUE_DISTANCE - delta.Magnitude) / 6, 0, 1)
	outer.Transparency, inner.Transparency = 1 - 0.23 * fade, 1 - 0.38 * fade
	outer.CFrame = CFrame.new(floor.Position + Vector3.new(0, 0.08, 0)) * flat
	inner.CFrame = outer.CFrame + Vector3.new(0, 0.018, 0)
	outer.Parent, inner.Parent = Workspace, Workspace

	if lastRoot == teacherRoot then
		local moved = (Vector3.new(position.X, 0, position.Z) - lastPosition).Magnitude
		if moved > 6 then
			distanceSinceStep = 0
		elseif moved > 0.12 then
			distanceSinceStep += moved
		end
		local now = os.clock()
		if distanceSinceStep >= 3.1 and now >= nextStep then
			distanceSinceStep, nextStep = 0, now + 0.27
			lowerPitch = not lowerPitch
			SoundPlayer.teacherStep(teacherRoot, if lowerPitch then 0.93 else 1.07)
		end
	else
		SoundPlayer.teacherStep(nil)
		distanceSinceStep, nextStep = 0, 0
	end
	lastRoot, lastPosition = teacherRoot, Vector3.new(position.X, 0, position.Z)
end

return TeacherPresence
