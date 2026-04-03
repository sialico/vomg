-- OxygenController.client.lua
-- HUD de oxígeno, alertas visuales y efectos de pantalla bajo el agua
-- Coloca en: StarterPlayerScripts/OxygenController

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local SoundService      = game:GetService("SoundService")

local RemoteSetup = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig  = require(ReplicatedStorage:WaitForChild("GameConfig"))

local player      = Players.LocalPlayer
local playerGui   = player:WaitForChild("PlayerGui")
local camera      = workspace.CurrentCamera

-- ══════════════════════════════════════════
--  CONSTRUIR HUD DE OXÍGENO
-- ══════════════════════════════════════════

local screenGui = Instance.new("ScreenGui")
screenGui.Name           = "OxygenHUD"
screenGui.ResetOnSpawn   = false
screenGui.IgnoreGuiInset = true
screenGui.Parent         = playerGui

-- Marco principal
local frame = Instance.new("Frame")
frame.Name            = "OxygenFrame"
frame.Size            = UDim2.new(0, 260, 0, 70)
frame.Position        = UDim2.new(0.5, -130, 1, -90)
frame.BackgroundColor3 = Color3.fromRGB(10, 20, 40)
frame.BackgroundTransparency = 0.3
frame.BorderSizePixel = 0
frame.Parent          = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- Ícono de tanque
local tankIcon = Instance.new("TextLabel")
tankIcon.Size   = UDim2.new(0, 50, 1, 0)
tankIcon.Position = UDim2.new(0, 5, 0, 0)
tankIcon.BackgroundTransparency = 1
tankIcon.Text   = "🫧"
tankIcon.Font   = Enum.Font.GothamBold
tankIcon.TextScaled = true
tankIcon.Parent = frame

-- Barra de fondo
local barBg = Instance.new("Frame")
barBg.Name   = "BarBg"
barBg.Size   = UDim2.new(0, 185, 0, 22)
barBg.Position = UDim2.new(0, 60, 0, 10)
barBg.BackgroundColor3 = Color3.fromRGB(30, 30, 60)
barBg.BorderSizePixel = 0
barBg.Parent = frame

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 8)
barCorner.Parent = barBg

-- Barra de oxígeno
local oxyBar = Instance.new("Frame")
oxyBar.Name   = "OxyBar"
oxyBar.Size   = UDim2.new(1, 0, 1, 0)
oxyBar.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
oxyBar.BorderSizePixel = 0
oxyBar.Parent = barBg

local oxyBarCorner = Instance.new("UICorner")
oxyBarCorner.CornerRadius = UDim.new(0, 8)
oxyBarCorner.Parent = oxyBar

-- Texto de tiempo
local timeLabel = Instance.new("TextLabel")
timeLabel.Name   = "TimeLabel"
timeLabel.Size   = UDim2.new(0, 185, 0, 26)
timeLabel.Position = UDim2.new(0, 60, 0, 36)
timeLabel.BackgroundTransparency = 1
timeLabel.Text   = "2:00"
timeLabel.TextColor3 = Color3.new(1, 1, 1)
timeLabel.Font   = Enum.Font.GothamBold
timeLabel.TextScaled = true
timeLabel.Parent = frame

-- Overlay de pantalla (azul bajo el agua / rojo al ahogarse)
local overlay = Instance.new("Frame")
overlay.Name              = "Overlay"
overlay.Size              = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3  = Color3.fromRGB(0, 80, 180)
overlay.BackgroundTransparency = 1
overlay.BorderSizePixel   = 0
overlay.ZIndex            = 5
overlay.Parent            = screenGui

-- Texto de advertencia grande
local warnLabel = Instance.new("TextLabel")
warnLabel.Name              = "WarnLabel"
warnLabel.Size              = UDim2.new(0, 400, 0, 80)
warnLabel.Position          = UDim2.new(0.5, -200, 0.35, 0)
warnLabel.BackgroundTransparency = 1
warnLabel.Text              = ""
warnLabel.TextColor3        = Color3.new(1, 1, 1)
warnLabel.Font              = Enum.Font.GothamBold
warnLabel.TextScaled        = true
warnLabel.TextStrokeTransparency = 0
warnLabel.ZIndex            = 10
warnLabel.Parent            = screenGui

-- ══════════════════════════════════════════
--  ESTADO LOCAL
-- ══════════════════════════════════════════

local currentOxy = GameConfig.Oxygen.StartAmount
local maxOxy     = GameConfig.Oxygen.StartAmount
local underwater = false
local warnTween  = nil

local function formatTime(seconds)
	local s = math.floor(seconds)
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function updateBar(amount, maxAmount)
	local pct = math.clamp(amount / maxAmount, 0, 1)

	local color
	if pct > 0.5 then
		color = Color3.fromRGB(0, 180, 255)
	elseif pct > 0.25 then
		color = Color3.fromRGB(255, 200, 0)
	else
		color = Color3.fromRGB(255, 60, 60)
	end

	TweenService:Create(oxyBar, TweenInfo.new(0.3), {
		Size = UDim2.new(pct, 0, 1, 0),
		BackgroundColor3 = color,
	}):Play()

	timeLabel.Text = formatTime(amount)
	timeLabel.TextColor3 = color
end

-- ══════════════════════════════════════════
--  EFECTOS BAJO EL AGUA
-- ══════════════════════════════════════════

RunService.Heartbeat:Connect(function()
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local wasUnderwater = underwater
	underwater = root.Position.Y < GameConfig.World.WaterSurface

	if underwater ~= wasUnderwater then
		if underwater then
			-- Entrar al agua: overlay azul suave
			TweenService:Create(overlay, TweenInfo.new(0.5), {
				BackgroundTransparency = 0.75,
				BackgroundColor3 = Color3.fromRGB(0, 60, 160),
			}):Play()
			frame.Visible = true
		else
			-- Salir del agua: limpiar overlay
			TweenService:Create(overlay, TweenInfo.new(0.8), {
				BackgroundTransparency = 1,
			}):Play()
			warnLabel.Text = ""
		end
	end

	-- Efecto de profundidad: más azul y oscuro cuanto más profundo
	if underwater then
		local depth = math.abs(math.min(root.Position.Y, 0))
		local darkFactor = math.clamp(depth / 60, 0, 0.55)
		overlay.BackgroundTransparency = 0.75 - darkFactor
	end
end)

-- ══════════════════════════════════════════
--  EVENTOS DEL SERVIDOR
-- ══════════════════════════════════════════

RemoteSetup.GetEvent("UpdateOxygen").OnClientEvent:Connect(function(amount, maxAmount)
	currentOxy = amount
	maxOxy     = maxAmount
	updateBar(amount, maxAmount)
end)

RemoteSetup.GetEvent("OxygenWarning").OnClientEvent:Connect(function(level)
	if level == "warn" then
		warnLabel.Text = "⚠ ¡Oxígeno bajo! Sube a la superficie"
		warnLabel.TextColor3 = Color3.fromRGB(255, 220, 0)

		-- Pulsar el texto
		if warnTween then warnTween:Cancel() end
		warnTween = TweenService:Create(warnLabel, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			TextTransparency = 0.4
		})
		warnTween:Play()

	elseif level == "critical" then
		warnLabel.Text = "💀 ¡OXÍGENO CRÍTICO!"
		warnLabel.TextColor3 = Color3.fromRGB(255, 60, 0)
		TweenService:Create(overlay, TweenInfo.new(0.3), {
			BackgroundColor3 = Color3.fromRGB(120, 0, 0),
			BackgroundTransparency = 0.5,
		}):Play()

	elseif level == "drowning" then
		warnLabel.Text = "💀 ¡TE ESTÁS AHOGANDO!"
		warnLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		-- Flash rojo
		TweenService:Create(overlay, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.2,
		}):Play()
	end
end)

RemoteSetup.GetEvent("OxygenRefilled").OnClientEvent:Connect(function()
	if warnTween then warnTween:Cancel() end
	warnLabel.Text = "✅ ¡Oxígeno recargado!"
	warnLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
	TweenService:Create(overlay, TweenInfo.new(0.5), {
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(0, 60, 160),
	}):Play()
	task.delay(2, function()
		if warnLabel.Text == "✅ ¡Oxígeno recargado!" then
			warnLabel.Text = ""
		end
	end)
end)
