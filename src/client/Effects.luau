--!nonstrict
-- Resposta às ações (M4.5): clarão nas bordas, tremor curto de câmera e confete.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Effects = {}
local gui = nil
local edge = nil
local reduced = false
local shakeConnection = nil

function Effects.setReducedMotion(value)
	reduced = value
end

function Effects.init(screen)
	gui = screen
	local frame = Instance.new("Frame")
	frame.Name = "Clarao"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.ZIndex = 0
	edge = Instance.new("UIStroke")
	edge.Thickness = 14
	edge.Transparency = 1
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = frame
	frame.Parent = screen
end

function Effects.flash(color)
	if not edge then
		return
	end
	edge.Color = color
	edge.Transparency = 0.15
	TweenService:Create(edge, TweenInfo.new(0.55, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
end

function Effects.shake(strength, duration)
	if reduced or shakeConnection then
		return
	end
	local started = os.clock()
	local humanoid = nil
	local player = game:GetService("Players").LocalPlayer
	humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	shakeConnection = RunService.RenderStepped:Connect(function()
		local left = 1 - (os.clock() - started) / duration
		if left <= 0 or not humanoid.Parent then
			shakeConnection:Disconnect()
			shakeConnection = nil
			humanoid.CameraOffset = Vector3.zero
			return
		end
		local amount = strength * left
		humanoid.CameraOffset = Vector3.new((math.random() - 0.5) * amount, (math.random() - 0.5) * amount, 0)
	end)
end

local CONFETTI = {
	Color3.fromRGB(255, 205, 100),
	Color3.fromRGB(92, 200, 140),
	Color3.fromRGB(90, 165, 240),
	Color3.fromRGB(240, 110, 130),
	Color3.fromRGB(185, 120, 240),
}

function Effects.confetti()
	if reduced or not gui or not Workspace.CurrentCamera then
		return
	end
	for _ = 1, 60 do
		local piece = Instance.new("Frame")
		piece.Name = "Confete"
		piece.BorderSizePixel = 0
		piece.Size = UDim2.fromOffset(math.random(7, 11), math.random(10, 16))
		piece.BackgroundColor3 = CONFETTI[math.random(#CONFETTI)]
		piece.Rotation = math.random(0, 180)
		local x = math.random()
		piece.Position = UDim2.new(x, 0, 0, -30)
		piece.ZIndex = 20
		piece.Parent = gui
		local time = 1.6 + math.random() * 1.6
		local fall = TweenService:Create(piece, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, math.random() * 0.6), {
			Position = UDim2.new(x + (math.random() - 0.5) * 0.2, 0, 1, 30),
			Rotation = piece.Rotation + math.random(-360, 360),
		})
		fall.Completed:Once(function()
			piece:Destroy()
		end)
		fall:Play()
	end
end

return Effects
