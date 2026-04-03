-- MainHUD.client.lua
-- HUD principal: monedas, alerta de tiburones, notificaciones, colección
-- Coloca en: StarterPlayerScripts/MainHUD

local Players        = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService   = game:GetService("TweenService")
local RunService     = game:GetService("RunService")

local RemoteSetup  = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local BrainrotData = require(ReplicatedStorage:WaitForChild("BrainrotData"))

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ══════════════════════════════════════════
--  GUI PRINCIPAL
-- ══════════════════════════════════════════

local mainGui = Instance.new("ScreenGui")
mainGui.Name         = "MainHUD"
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.Parent       = playerGui

-- ─────────────────────────────────────────
-- MONEDAS (esquina superior izquierda)
-- ─────────────────────────────────────────

local coinFrame = Instance.new("Frame")
coinFrame.Size   = UDim2.new(0, 160, 0, 46)
coinFrame.Position = UDim2.new(0, 10, 0, 10)
coinFrame.BackgroundColor3 = Color3.fromRGB(30, 20, 0)
coinFrame.BackgroundTransparency = 0.2
coinFrame.BorderSizePixel = 0
coinFrame.Parent = mainGui

local coinCorner = Instance.new("UICorner")
coinCorner.CornerRadius = UDim.new(0, 12)
coinCorner.Parent = coinFrame

local coinLabel = Instance.new("TextLabel")
coinLabel.Name   = "CoinLabel"
coinLabel.Size   = UDim2.new(1, -10, 1, 0)
coinLabel.Position = UDim2.new(0, 5, 0, 0)
coinLabel.BackgroundTransparency = 1
coinLabel.Text   = "🪙  0"
coinLabel.TextColor3 = Color3.fromRGB(255, 220, 50)
coinLabel.Font   = Enum.Font.GothamBold
coinLabel.TextScaled = true
coinLabel.TextXAlignment = Enum.TextXAlignment.Left
coinLabel.Parent = coinFrame

-- ─────────────────────────────────────────
-- ALERTA DE TIBURÓN (esquina superior derecha)
-- ─────────────────────────────────────────

local sharkAlert = Instance.new("Frame")
sharkAlert.Name   = "SharkAlert"
sharkAlert.Size   = UDim2.new(0, 220, 0, 54)
sharkAlert.Position = UDim2.new(1, -230, 0, 10)
sharkAlert.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
sharkAlert.BackgroundTransparency = 0.15
sharkAlert.BorderSizePixel = 0
sharkAlert.Visible = false
sharkAlert.Parent = mainGui

local sharkCorner = Instance.new("UICorner")
sharkCorner.CornerRadius = UDim.new(0, 12)
sharkCorner.Parent = sharkAlert

local sharkLabel = Instance.new("TextLabel")
sharkLabel.Size   = UDim2.new(1, -8, 1, 0)
sharkLabel.Position = UDim2.new(0, 4, 0, 0)
sharkLabel.BackgroundTransparency = 1
sharkLabel.Text   = "🦈  ¡TIBURÓN CERCA!"
sharkLabel.TextColor3 = Color3.new(1, 1, 1)
sharkLabel.Font   = Enum.Font.GothamBold
sharkLabel.TextScaled = true
sharkLabel.Parent = sharkAlert

-- ─────────────────────────────────────────
-- SISTEMA DE NOTIFICACIONES (centro-derecha)
-- ─────────────────────────────────────────

local notifStack = Instance.new("Frame")
notifStack.Name   = "NotifStack"
notifStack.Size   = UDim2.new(0, 300, 0, 300)
notifStack.Position = UDim2.new(1, -310, 0.5, -150)
notifStack.BackgroundTransparency = 1
notifStack.Parent = mainGui

local notifList = Instance.new("UIListLayout")
notifList.FillDirection = Enum.FillDirection.Vertical
notifList.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifList.Padding = UDim.new(0, 6)
notifList.Parent = notifStack

local function showNotification(text, color, duration)
	color    = color or Color3.new(1,1,1)
	duration = duration or 3

	local notif = Instance.new("Frame")
	notif.Size   = UDim2.new(1, 0, 0, 52)
	notif.BackgroundColor3 = Color3.fromRGB(15, 20, 50)
	notif.BackgroundTransparency = 0.1
	notif.BorderSizePixel = 0
	notif.Parent = notifStack

	local nCorner = Instance.new("UICorner")
	nCorner.CornerRadius = UDim.new(0, 12)
	nCorner.Parent = notif

	local stripe = Instance.new("Frame")
	stripe.Size   = UDim2.new(0, 5, 1, 0)
	stripe.BackgroundColor3 = color
	stripe.BorderSizePixel  = 0
	stripe.Parent = notif
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(0, 4)
	sc.Parent = stripe

	local label = Instance.new("TextLabel")
	label.Size   = UDim2.new(1, -18, 1, 0)
	label.Position = UDim2.new(0, 13, 0, 0)
	label.BackgroundTransparency = 1
	label.Text   = text
	label.TextColor3 = Color3.new(1,1,1)
	label.Font   = Enum.Font.Gotham
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Parent = notif

	-- Animar entrada
	notif.Position = UDim2.new(1.1, 0, 0, 0)
	TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
		Position = UDim2.new(0, 0, 0, 0)
	}):Play()

	-- Auto-desaparecer
	task.delay(duration, function()
		TweenService:Create(notif, TweenInfo.new(0.3), {
			BackgroundTransparency = 1,
			Position = UDim2.new(1.1, 0, 0, 0),
		}):Play()
		task.delay(0.35, function()
			notif:Destroy()
		end)
	end)
end

-- ─────────────────────────────────────────
-- CONTADOR DE COLECCIÓN (arriba centro)
-- ─────────────────────────────────────────

local collectionBadge = Instance.new("Frame")
collectionBadge.Size   = UDim2.new(0, 180, 0, 46)
collectionBadge.Position = UDim2.new(0.5, -90, 0, 10)
collectionBadge.BackgroundColor3 = Color3.fromRGB(10, 30, 60)
collectionBadge.BackgroundTransparency = 0.2
collectionBadge.BorderSizePixel = 0
collectionBadge.Parent = mainGui

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(0, 12)
badgeCorner.Parent = collectionBadge

local collLabel = Instance.new("TextLabel")
collLabel.Name   = "CollLabel"
collLabel.Size   = UDim2.new(1, -8, 1, 0)
collLabel.Position = UDim2.new(0, 4, 0, 0)
collLabel.BackgroundTransparency = 1
collLabel.Text   = "🧠  Colección: 0"
collLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
collLabel.Font   = Enum.Font.GothamBold
collLabel.TextScaled = true
collLabel.Parent = collectionBadge

-- ─────────────────────────────────────────
-- BOTÓN DE VER COLECCIÓN
-- ─────────────────────────────────────────

local collBtn = Instance.new("TextButton")
collBtn.Size   = UDim2.new(0, 80, 0, 80)
collBtn.Position = UDim2.new(0, 10, 0.5, 50)
collBtn.BackgroundColor3 = Color3.fromRGB(50, 0, 120)
collBtn.Text   = "🧠\nColección"
collBtn.TextColor3 = Color3.new(1,1,1)
collBtn.Font   = Enum.Font.GothamBold
collBtn.TextScaled = true
collBtn.ZIndex = 10
collBtn.Parent = mainGui

local collBtnCorner = Instance.new("UICorner")
collBtnCorner.CornerRadius = UDim.new(0, 16)
collBtnCorner.Parent = collBtn

-- ══════════════════════════════════════════
--  PANEL DE COLECCIÓN
-- ══════════════════════════════════════════

local collPanel = Instance.new("Frame")
collPanel.Name   = "CollectionPanel"
collPanel.Size   = UDim2.new(0, 620, 0, 500)
collPanel.Position = UDim2.new(0.5, -310, 0.5, -250)
collPanel.BackgroundColor3 = Color3.fromRGB(10, 15, 40)
collPanel.BorderSizePixel  = 0
collPanel.Visible  = false
collPanel.ZIndex   = 50
collPanel.Parent   = mainGui

local collPanelCorner = Instance.new("UICorner")
collPanelCorner.CornerRadius = UDim.new(0, 20)
collPanelCorner.Parent = collPanel

-- Header
local collHeader = Instance.new("TextLabel")
collHeader.Size   = UDim2.new(1, -60, 0, 55)
collHeader.BackgroundTransparency = 1
collHeader.Text   = "🧠  Mi Colección de Brainrots"
collHeader.TextColor3 = Color3.new(1,1,1)
collHeader.Font   = Enum.Font.GothamBold
collHeader.TextScaled = true
collHeader.ZIndex = 51
collHeader.Parent = collPanel

local collCloseBtn = Instance.new("TextButton")
collCloseBtn.Size   = UDim2.new(0, 44, 0, 44)
collCloseBtn.Position = UDim2.new(1, -50, 0, 6)
collCloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
collCloseBtn.Text   = "✕"
collCloseBtn.TextColor3 = Color3.new(1,1,1)
collCloseBtn.Font   = Enum.Font.GothamBold
collCloseBtn.TextScaled = true
collCloseBtn.ZIndex = 51
collCloseBtn.Parent = collPanel
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0.5,0)
cc.Parent = collCloseBtn

local collScroll = Instance.new("ScrollingFrame")
collScroll.Size   = UDim2.new(1, -20, 1, -65)
collScroll.Position = UDim2.new(0, 10, 0, 58)
collScroll.BackgroundTransparency = 1
collScroll.BorderSizePixel = 0
collScroll.CanvasSize = UDim2.new(0,0,0,0)
collScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
collScroll.ScrollBarThickness = 6
collScroll.ZIndex = 51
collScroll.Parent = collPanel

local collGrid = Instance.new("UIGridLayout")
collGrid.CellSize    = UDim2.new(0, 130, 0, 140)
collGrid.CellPadding = UDim2.new(0, 8, 0, 8)
collGrid.Parent      = collScroll

local collectionData = {}

local function updateCollectionPanel()
	for _, child in ipairs(collScroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	for _, brain in ipairs(BrainrotData.List) do
		local count   = collectionData[brain.Id] or 0
		local rarity  = BrainrotData.Rarities[brain.Rarity]
		local owned   = count > 0

		local card = Instance.new("Frame")
		card.Size   = UDim2.new(0, 130, 0, 140)
		card.BackgroundColor3 = owned and brain.BgColor or Color3.fromRGB(20, 20, 40)
		card.BackgroundTransparency = owned and 0.2 or 0.6
		card.BorderSizePixel = 0
		card.ZIndex = 52
		card.Parent = collScroll

		local cardCorner = Instance.new("UICorner")
		cardCorner.CornerRadius = UDim.new(0, 12)
		cardCorner.Parent = card

		-- Borde de rareza
		local stroke = Instance.new("UIStroke")
		stroke.Color     = owned and rarity.Color or Color3.fromRGB(50, 50, 50)
		stroke.Thickness = 2
		stroke.Parent    = card

		-- Ícono placeholder
		local icon = Instance.new("TextLabel")
		icon.Size   = UDim2.new(1, 0, 0.55, 0)
		icon.BackgroundTransparency = 1
		icon.Text   = owned and "🧠" or "🔒"
		icon.TextScaled = true
		icon.Font   = Enum.Font.GothamBold
		icon.TextColor3 = owned and rarity.Color or Color3.fromRGB(60, 60, 60)
		icon.ZIndex = 53
		icon.Parent = card

		local nameL = Instance.new("TextLabel")
		nameL.Size   = UDim2.new(1, -4, 0.25, 0)
		nameL.Position = UDim2.new(0, 2, 0.55, 0)
		nameL.BackgroundTransparency = 1
		nameL.Text   = owned and brain.Name or "???"
		nameL.TextColor3 = owned and Color3.new(1,1,1) or Color3.fromRGB(80, 80, 80)
		nameL.Font   = Enum.Font.GothamBold
		nameL.TextScaled = true
		nameL.TextWrapped = true
		nameL.ZIndex = 53
		nameL.Parent = card

		-- Contador de cantidad
		if count > 1 then
			local countLabel = Instance.new("TextLabel")
			countLabel.Size   = UDim2.new(0, 30, 0, 22)
			countLabel.Position = UDim2.new(1, -32, 0, 4)
			countLabel.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
			countLabel.BackgroundTransparency = 0
			countLabel.Text   = "x" .. count
			countLabel.TextColor3 = Color3.new(1,1,1)
			countLabel.Font   = Enum.Font.GothamBold
			countLabel.TextScaled = true
			countLabel.ZIndex = 54
			countLabel.Parent = card
			local cc2 = Instance.new("UICorner")
			cc2.CornerRadius = UDim.new(0, 6)
			cc2.Parent = countLabel
		end

		-- Rareza
		local rarL = Instance.new("TextLabel")
		rarL.Size   = UDim2.new(1, 0, 0.2, 0)
		rarL.Position = UDim2.new(0, 0, 0.8, 0)
		rarL.BackgroundTransparency = 1
		rarL.Text   = owned and ("✦ " .. rarity.Name) or ""
		rarL.TextColor3 = rarity.Color
		rarL.Font   = Enum.Font.GothamBold
		rarL.TextScaled = true
		rarL.ZIndex = 53
		rarL.Parent = card
	end
end

collBtn.MouseButton1Click:Connect(function()
	collPanel.Visible = not collPanel.Visible
	if collPanel.Visible then updateCollectionPanel() end
end)

collCloseBtn.MouseButton1Click:Connect(function()
	collPanel.Visible = false
end)

-- ══════════════════════════════════════════
--  EVENTOS REMOTOS
-- ══════════════════════════════════════════

RemoteSetup.GetEvent("UpdateCoins").OnClientEvent:Connect(function(amount)
	coinLabel.Text = "🪙  " .. tostring(amount)
end)

RemoteSetup.GetEvent("UpdateCollection").OnClientEvent:Connect(function(collection)
	collectionData = collection
	local total = 0
	for _, count in pairs(collection) do total = total + count end
	collLabel.Text = "🧠  Colección: " .. total
	if collPanel.Visible then updateCollectionPanel() end
end)

RemoteSetup.GetEvent("ShowNotification").OnClientEvent:Connect(function(text, color, duration)
	showNotification(text, color, duration)
end)

-- Tiburón
local sharkTween = nil
RemoteSetup.GetEvent("SharkAlert").OnClientEvent:Connect(function(level)
	if sharkTween then sharkTween:Cancel() end

	if level == "nearby" then
		sharkAlert.Visible = true
		sharkLabel.Text    = "🦈  ¡Tiburón cerca!"
		sharkAlert.BackgroundColor3 = Color3.fromRGB(200, 80, 0)
		sharkTween = TweenService:Create(sharkAlert, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.5,
		})
		sharkTween:Play()

	elseif level == "chasing" then
		sharkAlert.Visible = true
		sharkLabel.Text    = "🦈  ¡TE PERSIGUE!"
		sharkAlert.BackgroundColor3 = Color3.fromRGB(220, 0, 0)
		sharkTween = TweenService:Create(sharkAlert, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
			BackgroundTransparency = 0.1,
		})
		sharkTween:Play()

	elseif level == "safe" then
		TweenService:Create(sharkAlert, TweenInfo.new(0.5), {
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.5, function()
			sharkAlert.Visible = false
			sharkAlert.BackgroundTransparency = 0.15
		end)
	end
end)
