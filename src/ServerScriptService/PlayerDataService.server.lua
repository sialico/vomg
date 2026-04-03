-- PlayerDataService.server.lua
-- Guarda y carga datos del jugador usando DataStoreService
-- Coloca en: ServerScriptService/PlayerDataService

local Players          = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteSetup = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("RemoteSetup"))
local GameConfig  = require(ReplicatedStorage:WaitForChild("GameConfig"))

local PlayerDataStore = DataStoreService:GetDataStore("BrainrotIslandV1")

local PlayerDataService = {}
local playerData = {}  -- cache en memoria

-- Estructura por defecto de datos del jugador
local function defaultData()
	return {
		coins       = GameConfig.Coins.StartAmount,
		oxygen      = GameConfig.Oxygen.StartAmount,
		oxygenMax   = GameConfig.Oxygen.MaxAmount,
		collection  = {},    -- { brainrotId = count }
		slotsUnlocked = GameConfig.Base.StartUnlocked,
		displaySlots  = {},  -- { [slotIndex] = brainrotId | nil }
		totalCollected = 0,
		version     = 1,
	}
end

-- Cargar datos del DataStore (con reintentos)
local function loadData(userId)
	local success, data
	for attempt = 1, 3 do
		success, data = pcall(function()
			return PlayerDataStore:GetAsync("player_" .. userId)
		end)
		if success then break end
		task.wait(1)
	end

	if success and data then
		-- Migración: agregar campos nuevos si no existen
		local def = defaultData()
		for k, v in pairs(def) do
			if data[k] == nil then data[k] = v end
		end
		return data
	end
	return defaultData()
end

-- Guardar datos al DataStore
local function saveData(userId)
	local data = playerData[userId]
	if not data then return end

	local success, err
	for attempt = 1, 3 do
		success, err = pcall(function()
			PlayerDataStore:SetAsync("player_" .. userId, data)
		end)
		if success then break end
		task.wait(1)
	end

	if not success then
		warn("[PlayerDataService] Error guardando datos de " .. userId .. ": " .. tostring(err))
	end
end

-- ══════════════════════════════════════════
--  API PÚBLICA
-- ══════════════════════════════════════════

function PlayerDataService.Get(player)
	return playerData[player.UserId]
end

function PlayerDataService.AddCoins(player, amount)
	local data = playerData[player.UserId]
	if not data then return end
	data.coins = data.coins + amount
	RemoteSetup.GetEvent("UpdateCoins"):FireClient(player, data.coins)
end

function PlayerDataService.SpendCoins(player, amount)
	local data = playerData[player.UserId]
	if not data then return false end
	if data.coins < amount then return false end
	data.coins = data.coins - amount
	RemoteSetup.GetEvent("UpdateCoins"):FireClient(player, data.coins)
	return true
end

function PlayerDataService.AddBrainrot(player, brainrotId)
	local data = playerData[player.UserId]
	if not data then return end
	data.collection[brainrotId] = (data.collection[brainrotId] or 0) + 1
	data.totalCollected = data.totalCollected + 1
	RemoteSetup.GetEvent("UpdateCollection"):FireClient(player, data.collection)
end

function PlayerDataService.SetDisplaySlot(player, slotIndex, brainrotId)
	local data = playerData[player.UserId]
	if not data then return false end
	if slotIndex > data.slotsUnlocked then return false end
	data.displaySlots[slotIndex] = brainrotId
	return true
end

function PlayerDataService.AddOxygen(player, amount)
	local data = playerData[player.UserId]
	if not data then return end
	if amount == -1 then
		data.oxygenInfiniteUntil = os.time() + 3600
	else
		data.oxygen = math.min(data.oxygen + amount, data.oxygenMax)
	end
end

function PlayerDataService.Save(player)
	saveData(player.UserId)
end

-- ══════════════════════════════════════════
--  EVENTOS DE JUGADORES
-- ══════════════════════════════════════════

Players.PlayerAdded:Connect(function(player)
	local data = loadData(player.UserId)
	playerData[player.UserId] = data

	-- Esperar al personaje para enviar datos iniciales
	player.CharacterAdded:Connect(function()
		task.wait(1)  -- pequeño delay para que la UI cliente cargue
		RemoteSetup.GetEvent("UpdateCoins"):FireClient(player, data.coins)
		RemoteSetup.GetEvent("UpdateCollection"):FireClient(player, data.collection)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	saveData(player.UserId)
	playerData[player.UserId] = nil
end)

-- Auto-guardar cada 60 segundos
task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			saveData(player.UserId)
		end
	end
end)

-- RemoteFunction: GetPlayerData
RemoteSetup.GetFunction("GetPlayerData").OnServerInvoke = function(player)
	return playerData[player.UserId] or defaultData()
end

return PlayerDataService
