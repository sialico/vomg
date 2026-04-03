-- CollectionController.client.lua
-- Detecta brainrots cercanos, muestra prompts de recogida y efectos de colección
-- Coloca en: StarterPlayerScripts/CollectionController

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")

local RemoteSetup  = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig   = require(ReplicatedStorage:WaitForChild("GameConfig"))
local BrainrotData = require(ReplicatedStorage:WaitForChild("BrainrotData"))

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ══════════════════════════════════════════
--  UI DE RECOGIDA
-- ══════════════════════════════════════════

local collectGui = Instance.new("ScreenGui")
collectGui.Name         = "CollectGui"
collectGui.ResetOnSpawn = false
collectGui.Parent       = playerGui

-- Prompt "Pulsa E para recoger"
local promptFrame = Instance.new("Frame")
promptFrame.Name              = "PromptFrame"
promptFrame.Size              = UDim2.new(0, 280, 0, 80)
promptFrame.Position          = UDim2.new(0.5, -140, 0.65, 0)
promptFrame.BackgroundColor3  = Color3.fromRGB(10, 10, 30)
promptFrame.BackgroundTransparency = 0.2
promptFrame.BorderSizePixel   = 0
promptFrame.Visible           = false
promptFrame.Parent            = collectGui

local promptCorner = Instance.new("UICorner")
promptCorner.CornerRadius = UDim.new(0, 14)
promptCorner.Parent = promptFrame

local promptLabel = Instance.new("TextLabel")
promptLabel.Size              = UDim2.new(1, -10, 1, 0)
promptLabel.Position          = UDim2.new(0, 5, 0, 0)
promptLabel.BackgroundTransparency = 1
promptLabel.Text              = "[E] Recoger Brainrot"
promptLabel.TextColor3        = Color3.new(1, 1, 1)
promptLabel.Font              = Enum.Font.GothamBold
promptLabel.TextScaled        = true
promptLabel.Parent            = promptFrame

-- Barra de progreso de recogida
local collectBarBg = Instance.new("Frame")
collectBarBg.Name   = "ProgressBg"
collectBarBg.Size   = UDim2.new(0.9, 0, 0, 8)
collectBarBg.Position = UDim2.new(0.05, 0, 1, 2)
collectBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 60)
collectBarBg.BorderSizePixel  = 0
collectBarBg.Visible = false
collectBarBg.Parent  = promptFrame

local collectBar = Instance.new("Frame")
collectBar.Size   = UDim2.new(0, 0, 1, 0)
collectBar.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
collectBar.BorderSizePixel  = 0
collectBar.Parent = collectBarBg

local collectBarCorner = Instance.new("UICorner")
collectBarCorner.CornerRadius = UDim.new(0, 4)
collectBarCorner.Parent = collectBar

-- ──────────────────────────────────────────
-- Panel de notificación de colección (aparece al recoger)
-- ──────────────────────────────────────────

local collectNotif = Instance.new("Frame")
collectNotif.Name              = "CollectNotif"
collectNotif.Size              = UDim2.new(0, 320, 0, 120)
collectNotif.Position          = UDim2.new(0.5, -160, 0.5, -60)
collectNotif.BackgroundColor3  = Color3.fromRGB(10, 10, 30)
collectNotif.BackgroundTransparency = 0.1
collectNotif.BorderSizePixel   = 0
collectNotif.Visible           = false
collectNotif.ZIndex            = 20
collectNotif.Parent            = collectGui

local notifCorner = Instance.new("UICorner")
notifCorner.CornerRadius = UDim.new(0, 18)
notifCorner.Parent = collectNotif

local notifRarityStripe = Instance.new("Frame")
notifRarityStripe.Name   = "RarityStripe"
notifRarityStripe.Size   = UDim2.new(1, 0, 0.15, 0)
notifRarityStripe.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
notifRarityStripe.BorderSizePixel  = 0
notifRarityStripe.Parent = collectNotif

local notifStripCorner = Instance.new("UICorner")
notifStripCorner.CornerRadius = UDim.new(0, 18)
notifStripCorner.Parent = notifRarityStripe

local notifNameLabel = Instance.new("TextLabel")
notifNameLabel.Name   = "NameLabel"
notifNameLabel.Size   = UDim2.new(1, -10, 0.45, 0)
notifNameLabel.Position = UDim2.new(0, 5, 0.15, 0)
notifNameLabel.BackgroundTransparency = 1
notifNameLabel.Text   = "Skibidi Toilet"
notifNameLabel.TextColor3 = Color3.new(1,1,1)
notifNameLabel.Font   = Enum.Font.GothamBold
notifNameLabel.TextScaled = true
notifNameLabel.Parent = collectNotif

local notifRarityLabel = Instance.new("TextLabel")
notifRarityLabel.Name   = "RarityLabel"
notifRarityLabel.Size   = UDim2.new(1, 0, 0.25, 0)
notifRarityLabel.Position = UDim2.new(0, 0, 0.6, 0)
notifRarityLabel.BackgroundTransparency = 1
notifRarityLabel.Text   = "✦ Común"
notifRarityLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
notifRarityLabel.Font   = Enum.Font.GothamBold
notifRarityLabel.TextScaled = true
notifRarityLabel.Parent = collectNotif

local notifDescLabel = Instance.new("TextLabel")
notifDescLabel.Name   = "DescLabel"
notifDescLabel.Size   = UDim2.new(0.95, 0, 0.22, 0)
notifDescLabel.Position = UDim2.new(0.025, 0, 0.78, 0)
notifDescLabel.BackgroundTransparency = 1
notifDescLabel.Text   = ""
notifDescLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
notifDescLabel.Font   = Enum.Font.Gotham
notifDescLabel.TextScaled = true
notifDescLabel.TextWrapped = true
notifDescLabel.Parent = collectNotif

-- ══════════════════════════════════════════
--  ESTADO
-- ══════════════════════════════════════════

local nearestBrainrot = nil   -- { instanceName, position, distance }
local isCollecting    = false
local collectProgress = 0

-- ══════════════════════════════════════════
--  DETECCIÓN DE BRAINROTS CERCANOS
-- ══════════════════════════════════════════

RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	-- Solo buscar bajo el agua
	local isUnderwater = root.Position.Y < GameConfig.World.WaterSurface
	if not isUnderwater then
		promptFrame.Visible    = false
		collectBarBg.Visible   = false
		nearestBrainrot        = nil
		isCollecting           = false
		return
	end

	-- Buscar el brainrot más cercano dentro del radio
	local spawnFolder = workspace:FindFirstChild("BrainrotSpawns")
	if not spawnFolder then return end

	local closest, closestDist, closestName = nil, GameConfig.Brainrots.CollectRadius * 1.5, nil

	for _, model in ipairs(spawnFolder:GetChildren()) do
		if model:IsA("Model") and model.PrimaryPart then
			local dist = (root.Position - model.PrimaryPart.Position).Magnitude
			if dist < closestDist then
				closest     = model
				closestDist = dist
				closestName = model.Name
			end
		end
	end

	if closest then
		nearestBrainrot = { instanceName = closestName, position = closest.PrimaryPart.Position, distance = closestDist }
		promptFrame.Visible  = true
		promptLabel.Text     = "[E]  Recoger " .. closest.Name:gsub("_[0-9]+$", ""):gsub("_", " ")

		-- Progreso de recogida
		if isCollecting then
			collectProgress = collectProgress + dt / GameConfig.Brainrots.CollectTime
			collectBarBg.Visible = true
			TweenService:Create(collectBar, TweenInfo.new(0.05), {
				Size = UDim2.new(math.clamp(collectProgress, 0, 1), 0, 1, 0)
			}):Play()

			if collectProgress >= 1 then
				isCollecting    = false
				collectProgress = 0
				-- Enviar al servidor
				RemoteSetup.GetEvent("CollectBrainrot"):FireServer(closestName)
			end
		end
	else
		nearestBrainrot    = nil
		promptFrame.Visible  = false
		collectBarBg.Visible = false
		isCollecting         = false
		collectProgress      = 0
	end
end)

-- ══════════════════════════════════════════
--  INPUT: TECLA E O TAP MÓVIL
-- ══════════════════════════════════════════

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.E then
		if nearestBrainrot and not isCollecting then
			isCollecting    = true
			collectProgress = 0
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.E then
		if isCollecting then
			isCollecting    = false
			collectProgress = 0
		end
	end
end)

-- Botón táctil para móvil
local mobileBtn = Instance.new("TextButton")
mobileBtn.Name   = "MobileCollectBtn"
mobileBtn.Size   = UDim2.new(0, 90, 0, 90)
mobileBtn.Position = UDim2.new(1, -110, 1, -200)
mobileBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
mobileBtn.Text   = "🫧\nRECOGER"
mobileBtn.TextColor3 = Color3.new(1,1,1)
mobileBtn.Font   = Enum.Font.GothamBold
mobileBtn.TextScaled = true
mobileBtn.Visible = false   -- solo mostrar bajo el agua
mobileBtn.ZIndex  = 15
mobileBtn.Parent  = collectGui

local mobileBtnCorner = Instance.new("UICorner")
mobileBtnCorner.CornerRadius = UDim.new(0.5, 0)
mobileBtnCorner.Parent = mobileBtn

mobileBtn.MouseButton1Down:Connect(function()
	if nearestBrainrot and not isCollecting then
		isCollecting = true
		collectProgress = 0
	end
end)
mobileBtn.MouseButton1Up:Connect(function()
	isCollecting    = false
	collectProgress = 0
end)

-- Mostrar/ocultar botón móvil según profundidad
RunService.Heartbeat:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		mobileBtn.Visible = root.Position.Y < GameConfig.World.WaterSurface and nearestBrainrot ~= nil
	end
end)

-- ══════════════════════════════════════════
--  EFECTO VISUAL AL RECOGER
-- ══════════════════════════════════════════

local notifTween = nil

RemoteSetup.GetEvent("BrainrotCollected").OnClientEvent:Connect(function(brainData)
	if notifTween then notifTween:Cancel() end

	local rarity = BrainrotData.Rarities[brainData.Rarity]

	notifNameLabel.Text       = brainData.Name
	notifRarityLabel.Text     = "✦ " .. (rarity and rarity.Name or brainData.Rarity)
	notifRarityLabel.TextColor3 = rarity and rarity.Color or Color3.new(1,1,1)
	notifRarityStripe.BackgroundColor3 = rarity and rarity.Color or Color3.fromRGB(0, 180, 255)
	notifDescLabel.Text       = brainData.Desc or ""

	collectNotif.Visible      = true
	collectNotif.Position     = UDim2.new(0.5, -160, 0.5, -20)
	collectNotif.BackgroundTransparency = 0.1

	-- Animación de entrada
	TweenService:Create(collectNotif, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -160, 0.5, -60)
	}):Play()

	-- Ocultar después de 3 segundos
	task.delay(3, function()
		notifTween = TweenService:Create(collectNotif, TweenInfo.new(0.4), {
			BackgroundTransparency = 1,
		})
		notifTween:Play()
		notifTween.Completed:Connect(function()
			collectNotif.Visible = false
		end)
	end)
end)
