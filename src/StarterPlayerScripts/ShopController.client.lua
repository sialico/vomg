-- ShopController.client.lua
-- UI de la tienda: compras con Robux y con monedas
-- Coloca en: StarterPlayerScripts/ShopController

local Players              = game:GetService("Players")
local ReplicatedStorage    = game:GetService("ReplicatedStorage")
local MarketplaceService   = game:GetService("MarketplaceService")
local TweenService         = game:GetService("TweenService")

local RemoteSetup  = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig   = require(ReplicatedStorage:WaitForChild("GameConfig"))

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ══════════════════════════════════════════
--  CONSTRUIR UI DE LA TIENDA
-- ══════════════════════════════════════════

local shopGui = Instance.new("ScreenGui")
shopGui.Name         = "ShopGui"
shopGui.ResetOnSpawn = false
shopGui.Parent       = playerGui

-- Overlay de fondo
local bg = Instance.new("Frame")
bg.Name              = "Background"
bg.Size              = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3  = Color3.fromRGB(0, 0, 0)
bg.BackgroundTransparency = 0.4
bg.BorderSizePixel   = 0
bg.Visible           = false
bg.ZIndex            = 50
bg.Parent            = shopGui

-- Panel principal
local panel = Instance.new("Frame")
panel.Name              = "ShopPanel"
panel.Size              = UDim2.new(0, 600, 0, 480)
panel.Position          = UDim2.new(0.5, -300, 0.5, -240)
panel.BackgroundColor3  = Color3.fromRGB(15, 20, 50)
panel.BorderSizePixel   = 0
panel.Visible           = false
panel.ZIndex            = 51
panel.Parent            = shopGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 20)
panelCorner.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size   = UDim2.new(1, 0, 0, 60)
header.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
header.BorderSizePixel  = 0
header.ZIndex = 52
header.Parent = panel

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 20)
headerCorner.Parent = header

local headerLabel = Instance.new("TextLabel")
headerLabel.Size   = UDim2.new(0.8, 0, 1, 0)
headerLabel.BackgroundTransparency = 1
headerLabel.Text   = "🛒  Tienda del Buceador"
headerLabel.TextColor3 = Color3.new(1,1,1)
headerLabel.Font   = Enum.Font.GothamBold
headerLabel.TextScaled = true
headerLabel.ZIndex = 53
headerLabel.Parent = header

-- Botón cerrar
local closeBtn = Instance.new("TextButton")
closeBtn.Name   = "CloseBtn"
closeBtn.Size   = UDim2.new(0, 44, 0, 44)
closeBtn.Position = UDim2.new(1, -50, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text   = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font   = Enum.Font.GothamBold
closeBtn.TextScaled = true
closeBtn.ZIndex = 53
closeBtn.Parent = header

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0.5, 0)
closeBtnCorner.Parent = closeBtn

-- Pestañas
local tabFrame = Instance.new("Frame")
tabFrame.Size   = UDim2.new(1, -20, 0, 40)
tabFrame.Position = UDim2.new(0, 10, 0, 65)
tabFrame.BackgroundTransparency = 1
tabFrame.ZIndex = 52
tabFrame.Parent = panel

local function makeTab(name, text, xPos)
	local btn = Instance.new("TextButton")
	btn.Name   = name
	btn.Size   = UDim2.new(0.5, -5, 1, 0)
	btn.Position = UDim2.new(xPos, 0, 0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(30, 50, 100)
	btn.Text   = text
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font   = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.ZIndex = 53
	btn.Parent = tabFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = btn
	return btn
end

local robuxTab = makeTab("RobuxTab", "💎 Robux", 0)
local coinTab  = makeTab("CoinTab",  "🪙 Monedas", 0.5)

-- Scroll de productos
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name     = "ProductScroll"
scrollFrame.Size     = UDim2.new(1, -20, 1, -130)
scrollFrame.Position = UDim2.new(0, 10, 0, 115)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.ScrollBarThickness = 6
scrollFrame.ZIndex = 52
scrollFrame.Parent = panel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding   = UDim.new(0, 8)
listLayout.Parent    = scrollFrame

-- ══════════════════════════════════════════
--  CONSTRUIR TARJETAS DE PRODUCTO
-- ══════════════════════════════════════════

local currentTab = "Robux"

local function clearProducts()
	for _, child in ipairs(scrollFrame:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
end

local function makeProductCard(product, isRobux, index)
	local card = Instance.new("Frame")
	card.Name   = "Card_" .. index
	card.Size   = UDim2.new(1, -10, 0, 90)
	card.BackgroundColor3 = Color3.fromRGB(25, 35, 75)
	card.BorderSizePixel  = 0
	card.ZIndex = 53
	card.Parent = scrollFrame

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 12)
	cardCorner.Parent = card

	-- Ícono
	local icon = Instance.new("TextLabel")
	icon.Size   = UDim2.new(0, 70, 1, -10)
	icon.Position = UDim2.new(0, 5, 0, 5)
	icon.BackgroundColor3 = Color3.fromRGB(0, 60, 140)
	icon.Text   = isRobux and "💎" or "🪙"
	icon.TextScaled = true
	icon.Font   = Enum.Font.GothamBold
	icon.ZIndex = 54
	icon.Parent = card
	local iCorner = Instance.new("UICorner")
	iCorner.CornerRadius = UDim.new(0, 10)
	iCorner.Parent = icon

	-- Nombre
	local nameL = Instance.new("TextLabel")
	nameL.Size   = UDim2.new(0, 260, 0, 32)
	nameL.Position = UDim2.new(0, 85, 0, 8)
	nameL.BackgroundTransparency = 1
	nameL.Text   = product.Name
	nameL.TextColor3 = Color3.new(1,1,1)
	nameL.Font   = Enum.Font.GothamBold
	nameL.TextScaled = true
	nameL.TextXAlignment = Enum.TextXAlignment.Left
	nameL.ZIndex = 54
	nameL.Parent = card

	-- Descripción
	local descL = Instance.new("TextLabel")
	descL.Size   = UDim2.new(0, 260, 0, 28)
	descL.Position = UDim2.new(0, 85, 0, 42)
	descL.BackgroundTransparency = 1
	descL.Text   = product.Description
	descL.TextColor3 = Color3.fromRGB(160, 180, 220)
	descL.Font   = Enum.Font.Gotham
	descL.TextScaled = true
	descL.TextXAlignment = Enum.TextXAlignment.Left
	descL.ZIndex = 54
	descL.Parent = card

	-- Botón comprar
	local buyBtn = Instance.new("TextButton")
	buyBtn.Size   = UDim2.new(0, 120, 0, 50)
	buyBtn.Position = UDim2.new(1, -130, 0.5, -25)
	buyBtn.BackgroundColor3 = isRobux and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(200, 150, 0)
	buyBtn.Text   = isRobux and "💎 Comprar" or ("🪙 " .. (product.Cost or "?"))
	buyBtn.TextColor3 = Color3.new(1,1,1)
	buyBtn.Font   = Enum.Font.GothamBold
	buyBtn.TextScaled = true
	buyBtn.ZIndex = 54
	buyBtn.Parent = card

	local buyCorner = Instance.new("UICorner")
	buyCorner.CornerRadius = UDim.new(0, 10)
	buyCorner.Parent = buyBtn

	-- Acción
	buyBtn.MouseButton1Click:Connect(function()
		if isRobux then
			MarketplaceService:PromptProductPurchase(player, product.Id)
		else
			RemoteSetup.GetEvent("PurchaseCoinItem"):FireServer(index)
		end
	end)

	-- Hover
	buyBtn.MouseEnter:Connect(function()
		TweenService:Create(buyBtn, TweenInfo.new(0.15), {
			BackgroundColor3 = isRobux and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(255, 190, 0)
		}):Play()
	end)
	buyBtn.MouseLeave:Connect(function()
		TweenService:Create(buyBtn, TweenInfo.new(0.15), {
			BackgroundColor3 = isRobux and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(200, 150, 0)
		}):Play()
	end)

	return card
end

local function loadRobuxProducts()
	clearProducts()
	currentTab = "Robux"
	robuxTab.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
	coinTab.BackgroundColor3  = Color3.fromRGB(30, 50, 100)
	for i, product in ipairs(GameConfig.Shop.Products) do
		makeProductCard(product, true, i)
	end
end

local function loadCoinProducts()
	clearProducts()
	currentTab = "Coins"
	coinTab.BackgroundColor3  = Color3.fromRGB(180, 130, 0)
	robuxTab.BackgroundColor3 = Color3.fromRGB(30, 50, 100)
	for i, product in ipairs(GameConfig.Shop.CoinProducts) do
		makeProductCard(product, false, i)
	end
end

robuxTab.MouseButton1Click:Connect(loadRobuxProducts)
coinTab.MouseButton1Click:Connect(loadCoinProducts)

-- ══════════════════════════════════════════
--  ABRIR / CERRAR TIENDA
-- ══════════════════════════════════════════

local shopOpen = false

local function openShop()
	if shopOpen then return end
	shopOpen = true
	loadRobuxProducts()
	bg.Visible    = true
	panel.Visible = true
	panel.Size    = UDim2.new(0, 0, 0, 0)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	TweenService:Create(panel, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size     = UDim2.new(0, 600, 0, 480),
		Position = UDim2.new(0.5, -300, 0.5, -240),
	}):Play()
end

local function closeShop()
	if not shopOpen then return end
	shopOpen = false
	TweenService:Create(panel, TweenInfo.new(0.2), {
		Size     = UDim2.new(0, 0, 0, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
	}):Play()
	task.delay(0.2, function()
		bg.Visible    = false
		panel.Visible = false
	end)
end

closeBtn.MouseButton1Click:Connect(closeShop)
bg.MouseButton1Click:Connect(closeShop)

-- ══════════════════════════════════════════
--  BOTÓN DE TIENDA EN EL HUD
-- ══════════════════════════════════════════

local hudGui = Instance.new("ScreenGui")
hudGui.Name         = "ShopHudBtn"
hudGui.ResetOnSpawn = false
hudGui.Parent       = playerGui

local shopBtn = Instance.new("TextButton")
shopBtn.Size   = UDim2.new(0, 80, 0, 80)
shopBtn.Position = UDim2.new(0, 10, 0.5, -40)
shopBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 220)
shopBtn.Text   = "🛒\nTienda"
shopBtn.TextColor3 = Color3.new(1,1,1)
shopBtn.Font   = Enum.Font.GothamBold
shopBtn.TextScaled = true
shopBtn.ZIndex = 10
shopBtn.Parent = hudGui

local shopBtnCorner = Instance.new("UICorner")
shopBtnCorner.CornerRadius = UDim.new(0, 16)
shopBtnCorner.Parent = shopBtn

shopBtn.MouseButton1Click:Connect(openShop)

-- ══════════════════════════════════════════
--  FEEDBACK DE COMPRA
-- ══════════════════════════════════════════

RemoteSetup.GetEvent("PurchaseResult").OnClientEvent:Connect(function(success, msg)
	-- El mensaje se muestra via ShowNotification
end)
