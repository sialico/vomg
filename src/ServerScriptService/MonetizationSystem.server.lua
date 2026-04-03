-- MonetizationSystem.server.lua
-- Gestiona compras con Robux (DevProducts) y con monedas del juego
-- Coloca en: ServerScriptService/MonetizationSystem

local Players              = game:GetService("Players")
local MarketplaceService   = game:GetService("MarketplaceService")
local ReplicatedStorage    = game:GetService("ReplicatedStorage")

local RemoteSetup       = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig        = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- Carga diferida
local PlayerDataService
local OxygenSystem
task.defer(function()
	PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))
	OxygenSystem      = require(script.Parent:WaitForChild("OxygenSystem"))
end)

-- Construir mapa de DevProduct ID → configuración de producto
local productMap = {}
for _, product in ipairs(GameConfig.Shop.Products) do
	productMap[product.Id] = product
end

-- ══════════════════════════════════════════
--  PROCESAMIENTO DE COMPRA CON ROBUX
-- ══════════════════════════════════════════

MarketplaceService.ProcessReceipt = function(receiptInfo)
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)

	-- Si el jugador no está en el servidor, marcar como no procesado para reintentar
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local product = productMap[receiptInfo.ProductId]
	if not product then
		warn("[MonetizationSystem] ProductId desconocido: " .. receiptInfo.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local success = pcall(function()
		-- Oxígeno
		if product.OxygenBonus then
			if OxygenSystem then
				OxygenSystem.Refill(player, product.OxygenBonus)
			end
			if PlayerDataService then
				PlayerDataService.AddOxygen(player, product.OxygenBonus)
			end
		end

		-- Monedas
		if product.CoinBonus then
			if PlayerDataService then
				PlayerDataService.AddCoins(player, product.CoinBonus)
			end
		end

		-- Notificación al jugador
		local msg = "¡Compraste " .. product.Name .. "!"
		if product.OxygenBonus == -1 then
			msg = msg .. " ¡Oxígeno infinito por 1 hora! 🌊"
		elseif product.OxygenBonus then
			msg = msg .. " +" .. math.floor(product.OxygenBonus / 60) .. " min de oxígeno 🫧"
		elseif product.CoinBonus then
			msg = msg .. " +" .. product.CoinBonus .. " monedas 🪙"
		end

		RemoteSetup.GetEvent("ShowNotification"):FireClient(
			player, msg, Color3.fromRGB(255, 220, 0), 5
		)
		RemoteSetup.GetEvent("PurchaseResult"):FireClient(player, true, msg)
	end)

	if success then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	else
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

-- ══════════════════════════════════════════
--  COMPRAS CON MONEDAS DEL JUEGO
-- ══════════════════════════════════════════

RemoteSetup.GetEvent("PurchaseCoinItem").OnServerEvent:Connect(function(player, itemIndex)
	local item = GameConfig.Shop.CoinProducts[itemIndex]
	if not item then
		RemoteSetup.GetEvent("PurchaseResult"):FireClient(player, false, "Producto no encontrado.")
		return
	end

	if not PlayerDataService then
		RemoteSetup.GetEvent("PurchaseResult"):FireClient(player, false, "Sistema no listo.")
		return
	end

	-- Intentar gastar monedas
	local spent = PlayerDataService.SpendCoins(player, item.Cost)
	if not spent then
		RemoteSetup.GetEvent("PurchaseResult"):FireClient(
			player, false, "¡No tienes suficientes monedas! Necesitas " .. item.Cost .. " 🪙"
		)
		return
	end

	-- Aplicar efecto del ítem
	local pdata = PlayerDataService.Get(player)

	if item.OxygenBonus and OxygenSystem then
		OxygenSystem.Refill(player, item.OxygenBonus)
	end

	if item.SharkImmune and pdata then
		pdata.sharkImmuneUntil = os.time() + item.SharkImmune
	end

	if item.RadarTime and pdata then
		pdata.radarUntil = os.time() + item.RadarTime
	end

	local msg = "¡Compraste " .. item.Name .. "! (-" .. item.Cost .. " 🪙)"
	RemoteSetup.GetEvent("ShowNotification"):FireClient(
		player, msg, Color3.fromRGB(100, 255, 100), 4
	)
	RemoteSetup.GetEvent("PurchaseResult"):FireClient(player, true, msg)
end)

-- ══════════════════════════════════════════
--  PROMPT DE COMPRA ROBUX (iniciado desde cliente)
-- ══════════════════════════════════════════
-- El cliente llama directamente a MarketplaceService:PromptProductPurchase()
-- No se necesita evento servidor para eso.
-- Este script solo procesa el recibo una vez completada la compra.
