-- LoadingScreen.lua
-- Pantalla de carga animada con branding del juego
-- Coloca en: StarterGui/LoadingScreen (como LocalScript)

local Players       = game:GetService("Players")
local TweenService  = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ══════════════════════════════════════════
--  UI DE CARGA
-- ══════════════════════════════════════════

local loadGui = Instance.new("ScreenGui")
loadGui.Name            = "LoadingScreen"
loadGui.IgnoreGuiInset  = true
loadGui.ResetOnSpawn    = false
loadGui.DisplayOrder    = 999
loadGui.Parent          = playerGui

-- Fondo degradado océano
local bg = Instance.new("Frame")
bg.Size   = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(0, 30, 80)
bg.BorderSizePixel  = 0
bg.Parent = loadGui

-- Degradado
local gradient = Instance.new("UIGradient")
gradient.Color    = ColorSequence.new({
	ColorSequenceKeypoint.new(0,   Color3.fromRGB(0, 10, 40)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 60, 140)),
	ColorSequenceKeypoint.new(1,   Color3.fromRGB(0, 120, 200)),
})
gradient.Rotation = 90
gradient.Parent   = bg

-- Título principal
local titleLabel = Instance.new("TextLabel")
titleLabel.Size   = UDim2.new(0.8, 0, 0.15, 0)
titleLabel.Position = UDim2.new(0.1, 0, 0.2, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text   = "🧠 BRAINROT ISLAND 🏝"
titleLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
titleLabel.Font   = Enum.Font.GothamBold
titleLabel.TextScaled = true
titleLabel.TextStrokeTransparency = 0
titleLabel.TextStrokeColor3 = Color3.fromRGB(0, 80, 160)
titleLabel.Parent = loadGui

-- Subtítulo
local subLabel = Instance.new("TextLabel")
subLabel.Size   = UDim2.new(0.6, 0, 0.06, 0)
subLabel.Position = UDim2.new(0.2, 0, 0.35, 0)
subLabel.BackgroundTransparency = 1
subLabel.Text   = "¡Bucea y atrapa todos los brainrots!"
subLabel.TextColor3 = Color3.fromRGB(180, 230, 255)
subLabel.Font   = Enum.Font.Gotham
subLabel.TextScaled = true
subLabel.Parent = loadGui

-- Burbuja decorativa grande
local bubble1 = Instance.new("Frame")
bubble1.Size   = UDim2.new(0, 120, 0, 120)
bubble1.Position = UDim2.new(0.15, 0, 0.55, 0)
bubble1.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
bubble1.BackgroundTransparency = 0.7
bubble1.BorderSizePixel = 0
bubble1.Parent = loadGui
local bc1 = Instance.new("UICorner")
bc1.CornerRadius = UDim.new(0.5, 0)
bc1.Parent = bubble1

local bubble2 = Instance.new("Frame")
bubble2.Size   = UDim2.new(0, 70, 0, 70)
bubble2.Position = UDim2.new(0.7, 0, 0.6, 0)
bubble2.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
bubble2.BackgroundTransparency = 0.6
bubble2.BorderSizePixel = 0
bubble2.Parent = loadGui
local bc2 = Instance.new("UICorner")
bc2.CornerRadius = UDim.new(0.5, 0)
bc2.Parent = bubble2

-- Barra de carga
local barBg = Instance.new("Frame")
barBg.Size   = UDim2.new(0.6, 0, 0, 20)
barBg.Position = UDim2.new(0.2, 0, 0.78, 0)
barBg.BackgroundColor3 = Color3.fromRGB(0, 40, 100)
barBg.BorderSizePixel  = 0
barBg.Parent = loadGui
local bbCorner = Instance.new("UICorner")
bbCorner.CornerRadius = UDim.new(0, 10)
bbCorner.Parent = barBg

local loadBar = Instance.new("Frame")
loadBar.Size   = UDim2.new(0, 0, 1, 0)
loadBar.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
loadBar.BorderSizePixel  = 0
loadBar.Parent = barBg
local lbCorner = Instance.new("UICorner")
lbCorner.CornerRadius = UDim.new(0, 10)
lbCorner.Parent = loadBar

local loadText = Instance.new("TextLabel")
loadText.Size   = UDim2.new(0.6, 0, 0.06, 0)
loadText.Position = UDim2.new(0.2, 0, 0.84, 0)
loadText.BackgroundTransparency = 1
loadText.Text   = "Cargando el océano..."
loadText.TextColor3 = Color3.fromRGB(150, 200, 255)
loadText.Font   = Enum.Font.Gotham
loadText.TextScaled = true
loadText.Parent = loadGui

-- Tips de juego
local tips = {
	"💡 Tip: Cuanto más profundo, más raros los brainrots",
	"💡 Tip: Los tiburones temen a los jugadores con señuelos",
	"💡 Tip: Sube a la superficie para recargar oxígeno gratis",
	"💡 Tip: Los brainrots brillan bajo el agua, ¡búscalos!",
	"💡 Tip: Llena todos los pedestales de tu base para recompensas",
	"💡 Tip: El Skibidi Prime solo aparece muy profundo de noche",
}

local tipLabel = Instance.new("TextLabel")
tipLabel.Size   = UDim2.new(0.7, 0, 0.06, 0)
tipLabel.Position = UDim2.new(0.15, 0, 0.91, 0)
tipLabel.BackgroundTransparency = 1
tipLabel.Text   = tips[math.random(#tips)]
tipLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
tipLabel.Font   = Enum.Font.GothamBold
tipLabel.TextScaled = true
tipLabel.TextWrapped = true
tipLabel.Parent = loadGui

-- ══════════════════════════════════════════
--  ANIMACIONES
-- ══════════════════════════════════════════

-- Burbujas flotando
task.spawn(function()
	while loadGui.Parent do
		TweenService:Create(bubble1, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			Position = UDim2.new(0.15, 0, 0.48, 0)
		}):Play()
		TweenService:Create(bubble2, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			Position = UDim2.new(0.7, 0, 0.55, 0)
		}):Play()
		task.wait(100)
	end
end)

-- Título pulsando
TweenService:Create(titleLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
	TextColor3 = Color3.fromRGB(100, 255, 255)
}):Play()

-- ══════════════════════════════════════════
--  SIMULACIÓN DE CARGA
-- ══════════════════════════════════════════

local loadMessages = {
	"Llenando el océano de agua...",
	"Colocando los arrecifes...",
	"Soltando los tiburones...",
	"Plantando los brainrots...",
	"Inflando los tanques de oxígeno...",
	"¡Listo para bucear!",
}

task.spawn(function()
	for i, msg in ipairs(loadMessages) do
		loadText.Text = msg
		TweenService:Create(loadBar, TweenInfo.new(0.4), {
			Size = UDim2.new(i / #loadMessages, 0, 1, 0)
		}):Play()
		task.wait(0.6)
	end

	-- Esperar a que el personaje aparezca
	local char = player.Character or player.CharacterAdded:Wait()
	char:WaitForChild("HumanoidRootPart")
	task.wait(0.5)

	-- Fade out
	TweenService:Create(loadGui, TweenInfo.new(1), {
		-- ScreenGui no tiene BackgroundTransparency, así que difuminamos cada elemento
	}):Play()
	TweenService:Create(bg, TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(titleLabel, TweenInfo.new(1), { TextTransparency = 1 }):Play()
	TweenService:Create(subLabel,   TweenInfo.new(1), { TextTransparency = 1 }):Play()
	TweenService:Create(loadText,   TweenInfo.new(1), { TextTransparency = 1 }):Play()
	TweenService:Create(tipLabel,   TweenInfo.new(1), { TextTransparency = 1 }):Play()
	TweenService:Create(barBg,      TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(loadBar,    TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(bubble1,    TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(bubble2,    TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()

	task.wait(1.1)
	loadGui:Destroy()
end)
